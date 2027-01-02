import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_sms/flutter_sms.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../services/tts_service.dart';
import '../theme.dart';
import 'emergency_setup_screen.dart';
import 'emergency_history_screen.dart';

class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({super.key});
  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen> {
  static const _phrases = [
    ['I need help!', 'Kailangan ko ng tulong!'],
    ['Call a doctor!', 'Tumawag ng doktor!'],
    ["There's an emergency!", 'May emergency!'],
    ['Call the police!', 'Tumawag ng pulis!'],
  ];

  final TextEditingController _noteController = TextEditingController();

  String? _lastTapped;
  Timer? _tapClearTimer;
  String? _speakingPhrase;
  Timer? _speakClearTimer;

  // SMS & GPS State
  bool _isSending = false;
  String _gpsStatus = 'Waiting...';

  @override
  void dispose() {
    _noteController.dispose();
    _tapClearTimer?.cancel();
    _speakClearTimer?.cancel();
    super.dispose();
  }

  // ═══════════════════════════════════════════════════════════
  // GPS & SMS LOGIC
  // ═══════════════════════════════════════════════════════════

  Future<Position?> _getLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() => _gpsStatus = 'GPS Disabled');

      // --- NEW: Prompt the user to turn on GPS ---
      if (mounted) {
        bool? turnOn = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: const Text('Location is OFF'),
            content: const Text(
              'Your phone\'s location is turned off.\n\n'
              'Without it, your emergency contacts will not receive your Google Maps link.\n\n'
              'Do you want to turn it on now?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Skip'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Turn On'),
              ),
            ],
          ),
        );

        if (turnOn == true) {
          // Open the phone's location settings
          await Geolocator.openLocationSettings();

          // Wait a moment for the user to turn it on
          await Future.delayed(const Duration(seconds: 2));

          // Check again after they return
          bool enabledNow = await Geolocator.isLocationServiceEnabled();
          if (!enabledNow) {
            setState(() => _gpsStatus = 'GPS Still Disabled');
            return null;
          }
        } else {
          return null; // User chose to skip
        }
      }
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() => _gpsStatus = 'Permission Denied');
        return null;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      setState(() => _gpsStatus = 'Permission Permanently Denied');
      return null;
    }

    setState(() => _gpsStatus = 'Acquiring...');
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 30),
      );
      setState(() => _gpsStatus = 'Location Acquired');
      return position;
    } catch (e) {
      setState(() => _gpsStatus = 'GPS Failed');
      return null;
    }
  }

  Future<void> _sendEmergencyAlert(AppState state, String note) async {
    setState(() {
      _isSending = true;
      _gpsStatus = 'Waiting...';
    });

    final recipientsLabel = state.contacts
        .map((c) => '${c.name} (${c.phone})')
        .join(', ');

    // 0. Ask for the SMS permission first (needed for direct sending)
    debugPrint(
      '[SMS] ▶ Send pressed (contacts: ${state.contacts.length}, gps: ${state.includeGps})',
    );
    final smsStatus = await Permission.sms.request();
    debugPrint('[SMS] permission: $smsStatus');
    if (!smsStatus.isGranted) {
      debugPrint('[SMS] ✖ stopped: SMS permission not granted');
      await state.addEmergencyAlert(
        EmergencyAlertEntry(
          message: 'Alert was not sent',
          recipients: recipientsLabel,
          success: false,
          detail: 'SMS permission was denied',
        ),
      );
      if (mounted) {
        setState(() => _isSending = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ SMS permission is required to send alerts'),
            backgroundColor: AppColors.red,
          ),
        );
      }
      return;
    }

    // 1. Get GPS Location (if enabled)
    Position? position;
    if (state.includeGps) {
      position = await _getLocation();
      debugPrint(
        '[SMS] GPS: $_gpsStatus, position: ${position?.latitude}, ${position?.longitude}',
      );
    }

    // 2. Build the SMS Body
    String locationLink = 'GPS Unavailable';
    if (position != null) {
      locationLink =
          'https://maps.google.com/?q=${position.latitude},${position.longitude}';
    }

    final baseMessage = 'EMERGENCY!\n${state.alertName} needs help!';
    final notePart = note.isNotEmpty ? '\nNote: $note' : '';
    final locationPart = '\nLocation: $locationLink';
    final timePart = '\nTime: ${_timeLabel()}';

    final finalMessage = '$baseMessage$notePart$locationPart$timePart';

    // 3. Get Recipients
    final recipients = state.contacts.map((c) => c.phone).toList();
    debugPrint('[SMS] recipients: $recipients');
    debugPrint('[SMS] message (${finalMessage.length} chars):\n$finalMessage');
    if (recipients.isEmpty) {
      debugPrint('[SMS] ✖ stopped: no contacts saved');
      setState(() => _isSending = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('❌ No emergency contacts saved!'),
            action: SnackBarAction(
              label: 'ADD',
              textColor: Colors.white,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EmergencySetupScreen()),
              ),
            ),
            backgroundColor: AppColors.red,
          ),
        );
      }
      return;
    }

    // 4. Send SMS
    try {
      debugPrint('[SMS] sending to ${recipients.length} contact(s)...');
      final result = await sendSMS(
        message: finalMessage,
        recipients: recipients,
        sendDirect: true,
      );
      debugPrint(
        '[SMS] ✔ plugin result: $result (handed to Android, delivery not confirmed)',
      );

      await state.addEmergencyAlert(
        EmergencyAlertEntry(
          message: finalMessage,
          recipients: recipientsLabel,
          success: true,
          hasGps: position != null,
        ),
      );

      if (mounted) {
        setState(() => _isSending = false);
        _showSuccessDialog(recipients.length, position != null);
      }
    } catch (e) {
      debugPrint('[SMS] ✖ FAILED: $e');
      final reason = e is PlatformException
          ? (e.message ?? e.toString())
          : e.toString();
      await state.addEmergencyAlert(
        EmergencyAlertEntry(
          message: finalMessage,
          recipients: recipientsLabel,
          success: false,
          detail: reason,
          hasGps: position != null,
        ),
      );
      if (mounted) {
        setState(() => _isSending = false);
        _showSmsFailedDialog(reason, finalMessage);
      }
    }
  }

  // 12-hour time with AM/PM, e.g. "11:03 AM"
  String _timeLabel() {
    final t = DateTime.now();
    final hour = t.hour > 12 ? t.hour - 12 : (t.hour == 0 ? 12 : t.hour);
    final minute = t.minute.toString().padLeft(2, '0');
    final period = t.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  // One-tap share: builds the same alert (with GPS link) and opens the
  // share sheet right away, without trying SMS first.
  Future<void> _shareAlertNow(AppState state) async {
    final note = _noteController.text.trim();
    setState(() {
      _isSending = true;
      _gpsStatus = 'Waiting...';
    });

    Position? position;
    if (state.includeGps) {
      position = await _getLocation();
    }

    final locationLink = position != null
        ? 'https://maps.google.com/?q=${position.latitude},${position.longitude}'
        : 'GPS Unavailable';
    final message =
        'EMERGENCY!\n${state.alertName} needs help!'
        '${note.isNotEmpty ? '\nNote: $note' : ''}'
        '\nLocation: $locationLink'
        '\nTime: ${_timeLabel()}';

    if (mounted) setState(() => _isSending = false);
    debugPrint('[SHARE] opening share sheet (${message.length} chars)');
    await _shareViaApp(message);
  }

  // Backup when the SMS fails: share the same alert through any app
  // (Messenger, WhatsApp, Viber, Telegram...). Needs mobile data or Wi-Fi.
  Future<void> _shareViaApp(String message) async {
    try {
      await SharePlus.instance.share(ShareParams(text: message));
    } catch (e) {
      debugPrint('[SMS] share failed: $e');
    }
  }

  void _showSmsFailedDialog(String reason, String message) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.error_outline, color: AppColors.red, size: 24),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'SMS was not sent',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(reason, style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 12),
            const Text(
              'Send the same alert through another app instead '
              '(needs mobile data or Wi-Fi).',
              style: TextStyle(fontSize: 12, color: AppColors.textSoft),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              _shareViaApp(message);
            },
            icon: const Icon(Icons.share_rounded, size: 18),
            label: const Text('Send via app'),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog(int contactCount, bool hasGps) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: AppColors.green, size: 24),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Alert Sent!',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'SMS sent to $contactCount contacts.',
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(
              hasGps ? '📍 GPS location included' : '⚠️ GPS was not available',
              style: TextStyle(
                fontSize: 12,
                color: hasGps ? AppColors.green : AppColors.orange,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showSendDialog(AppState state) {
    final note = _noteController.text.trim();

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: AppColors.red,
              size: 24,
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Send emergency alert?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'SMS will be sent to:',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSoft,
                ),
              ),
              const SizedBox(height: 6),
              ...state.contacts.map(
                (c) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '• ${c.name}  (${c.phone})',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  'EMERGENCY!\n${state.alertName} needs help!'
                  '${note.isNotEmpty ? '\nNote: $note' : ''}'
                  '\nLocation: https://maps.google.com/?q=...',
                  style: const TextStyle(fontSize: 12, height: 1.35),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              _sendEmergencyAlert(state, note);
            },
            child: const Text('SEND NOW'),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // UI HELPERS
  // ═══════════════════════════════════════════════════════════

  void _flashTap(String key) {
    setState(() => _lastTapped = key);
    _tapClearTimer?.cancel();
    _tapClearTimer = Timer(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => _lastTapped = null);
    });
  }

  Future<void> _speakPhrase(AppState state, String en, String fil) async {
    final text = state.speechLanguage == 'fil' ? fil : en;
    setState(() => _speakingPhrase = en);
    final estimated = Duration(
      milliseconds: (text.length * 80).clamp(1500, 8000),
    );

    await TtsService.speak(
      text,
      lang: state.speechLanguage,
      speed: state.speechSpeed,
    );

    _speakClearTimer?.cancel();
    _speakClearTimer = Timer(estimated, () {
      if (mounted && _speakingPhrase == en) {
        setState(() => _speakingPhrase = null);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppColors.red,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ── Red top banner ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              color: AppColors.red,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'WORKS WITHOUT CAMERA',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Emergency',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: AppColors.green,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'ONLINE — READY',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Content (Dark Mode Supported) ──
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    // ── No contacts yet: tap to add ──
                    if (state.contacts.isEmpty) ...[
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const EmergencySetupScreen(),
                          ),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.orange.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.orange),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.person_add_alt_1,
                                color: AppColors.orange,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'No emergency contacts yet. Tap to add.',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                    color: Theme.of(
                                      context,
                                    ).textTheme.bodyLarge?.color,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right,
                                color: AppColors.orange,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],

                    // ── Big alert card ──
                    Material(
                      color: isDark ? AppColors.navyLight : AppColors.navy,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: _isSending ? null : () => _showSendDialog(state),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: AppColors.red,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: _isSending
                                    ? const Padding(
                                        padding: EdgeInsets.all(12),
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.warning_amber_rounded,
                                        color: Colors.white,
                                      ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _isSending
                                          ? 'SENDING...'
                                          : 'SEND EMERGENCY ALERT',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _isSending
                                          ? 'Acquiring GPS & sending SMS'
                                          : 'SMS + location to ${state.contacts.length} contacts',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right,
                                color: Colors.white54,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // ── Share the alert through any app (needs data) ──
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.red,
                        side: const BorderSide(color: AppColors.red),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _isSending
                          ? null
                          : () => _shareAlertNow(state),
                      icon: const Icon(Icons.share_rounded, size: 18),
                      label: const Text(
                        'SHARE ALERT VIA APP (DATA)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // ── Optional note ──
                    const Text(
                      'NOTE (OPTIONAL)',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: AppColors.textSoft,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _noteController,
                      style: TextStyle(
                        fontSize: 14,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                      maxLines: 2,
                      maxLength: 100,
                      decoration: InputDecoration(
                        hintText: 'Add context (e.g. where you are)',
                        hintStyle: const TextStyle(
                          color: AppColors.textSoft,
                          fontSize: 13,
                        ),
                        filled: true,
                        fillColor: Theme.of(context).cardColor,
                        counterStyle: const TextStyle(
                          color: AppColors.textSoft,
                          fontSize: 10,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: isDark ? Colors.white12 : AppColors.border,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: isDark ? Colors.white12 : AppColors.border,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppColors.red,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // ── GPS status ──
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark ? Colors.white12 : AppColors.border,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                size: 16,
                                color: AppColors.textSoft,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'GPS STATUS',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.6,
                                  color: Theme.of(
                                    context,
                                  ).textTheme.bodyLarge?.color,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                !state.includeGps
                                    ? 'Disabled in Settings'
                                    : (_gpsStatus == 'Waiting...'
                                          ? 'Ready'
                                          : _gpsStatus),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color:
                                      (!state.includeGps ||
                                          _gpsStatus == 'GPS Failed')
                                      ? AppColors.grey
                                      : (_gpsStatus == 'Location Acquired'
                                            ? AppColors.green
                                            : AppColors.orange),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: _gpsStatus == 'Location Acquired'
                                  ? 1.0
                                  : (_gpsStatus == 'Acquiring...' ? 0.5 : 0.0),
                              minHeight: 5,
                              backgroundColor: isDark
                                  ? Colors.white12
                                  : AppColors.border,
                              valueColor: const AlwaysStoppedAnimation(
                                AppColors.green,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Contacts ──
                    Row(
                      children: state.contacts.map((c) {
                        final initial = c.name.isNotEmpty
                            ? c.name[0].toUpperCase()
                            : '?';
                        return Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const EmergencySetupScreen(),
                              ),
                            ),
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: c == state.contacts.last ? 0 : 8,
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                  horizontal: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).cardColor,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isDark
                                        ? Colors.white12
                                        : AppColors.border,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? AppColors.pink.withOpacity(0.2)
                                            : AppColors.pinkSoft,
                                        shape: BoxShape.circle,
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        initial,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.pink,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      c.name,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                        color: Theme.of(
                                          context,
                                        ).textTheme.bodyLarge?.color,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      c.phone,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 9,
                                        color: AppColors.textSoft,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),

                    // ── Alert history button ──
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const EmergencyHistoryScreen(),
                        ),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isDark ? Colors.white12 : AppColors.border,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.history_rounded,
                              size: 18,
                              color: AppColors.textSoft,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Alert history',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: Theme.of(
                                    context,
                                  ).textTheme.bodyLarge?.color,
                                ),
                              ),
                            ),
                            Text(
                              '${state.emergencyAlerts.length}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSoft,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.chevron_right,
                              color: AppColors.grey,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    const Text(
                      'OR SPEAK A PHRASE',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                        color: AppColors.textSoft,
                      ),
                    ),
                    const SizedBox(height: 12),

                    ..._phrases.map(
                      (p) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _EmergencyPhrase(
                          en: p[0],
                          fil: p[1],
                          isFlashing: _lastTapped == p[0],
                          isSpeaking: _speakingPhrase == p[0],
                          onTap: () => _flashTap(p[0]),
                          onSpeak: () => _speakPhrase(state, p[0], p[1]),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmergencyPhrase extends StatelessWidget {
  final String en;
  final String fil;
  final bool isFlashing;
  final bool isSpeaking;
  final VoidCallback onTap;
  final VoidCallback onSpeak;

  const _EmergencyPhrase({
    required this.en,
    required this.fil,
    required this.isFlashing,
    required this.isSpeaking,
    required this.onTap,
    required this.onSpeak,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        splashColor: AppColors.red.withOpacity(0.10),
        highlightColor: AppColors.red.withOpacity(0.05),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isFlashing
                ? AppColors.red.withOpacity(0.08)
                : Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isFlashing
                  ? AppColors.red
                  : (isDark ? Colors.white12 : AppColors.border),
              width: isFlashing ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      en,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(fil, style: AppText.small),
                  ],
                ),
              ),
              _SpeakButton(isSpeaking: isSpeaking, onTap: onSpeak),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpeakButton extends StatefulWidget {
  final bool isSpeaking;
  final VoidCallback onTap;
  const _SpeakButton({required this.isSpeaking, required this.onTap});
  @override
  State<_SpeakButton> createState() => _SpeakButtonState();
}

class _SpeakButtonState extends State<_SpeakButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    if (widget.isSpeaking) _pulseController.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant _SpeakButton old) {
    super.didUpdateWidget(old);
    if (widget.isSpeaking && !old.isSpeaking) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.isSpeaking && old.isSpeaking) {
      _pulseController.stop();
      _pulseController.value = 0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final speaking = widget.isSpeaking;
    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          final scale = speaking ? 1.0 + 0.15 * _pulseController.value : 1.0;
          return Transform.scale(
            scale: scale,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: speaking ? AppColors.red : AppColors.redSoft,
                shape: BoxShape.circle,
                border: Border.all(
                  color: speaking ? AppColors.red : AppColors.redSoft,
                  width: speaking ? 2 : 1,
                ),
                boxShadow: speaking
                    ? [
                        BoxShadow(
                          color: AppColors.red.withOpacity(0.45),
                          blurRadius: 12,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                speaking ? Icons.volume_up_rounded : Icons.play_arrow_rounded,
                size: 20,
                color: speaking ? Colors.white : AppColors.red,
              ),
            ),
          );
        },
      ),
    );
  }
}
