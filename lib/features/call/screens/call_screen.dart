import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/dev/mock_data.dart';
import 'package:sarachat/features/projects/data/models/project.dart';
import 'package:sarachat/shared/widgets/avatar.dart';
import 'package:sarachat/core/utils/app_toast.dart';

class CallScreen extends StatefulWidget {
  final Project project;
  final bool isVideo;

  const CallScreen({
    super.key,
    required this.project,
    this.isVideo = false,
  });

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen>
    with SingleTickerProviderStateMixin {
  late bool _isVideo;
  bool _isMuted = false;
  bool _isCameraOff = false;
  bool _isSpeakerOn = true;
  bool _isFrontCamera = true;
  int _secondsElapsed = 0;
  Timer? _callTimer;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _isVideo = widget.isVideo;
    _isCameraOff = !_isVideo;

    // Timer for call duration
    _callTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _secondsElapsed++;
        });
      }
    });

    // Concentric pulse animation for voice call
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _callTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  String _formatDuration(int seconds) {
    final mins = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  String _getProjectInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final data = MockData.instance;
    final participants = widget.project.teamIds.map(data.userById).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar with iOS Rounded Back Arrow
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.project.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: Color(0xFF22C55E),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${_isVideo ? "Video Call" : "Voice Call"} · ${_formatDuration(_secondsElapsed)}',
                              style: TextStyle(
                                color: Colors.white.withAlpha(190),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Encrypted Lock badge
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(20),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.lock_outline_rounded,
                          size: 12,
                          color: Colors.white.withAlpha(200),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Encrypted',
                          style: TextStyle(
                            color: Colors.white.withAlpha(200),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ),

            const Divider(color: Color(0xFF1E293B), height: 1),

            // Main Call View Area (Voice or Video)
            Expanded(
              child: _isVideo
                  ? _buildVideoGrid(participants)
                  : _buildVoiceCallView(),
            ),

            // Bottom Floating Controls
            _buildBottomControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildVoiceCallView() {
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated Pulse Rings around Project Avatar
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      // Outer pulse ring
                      Container(
                        width: 170 + (_pulseController.value * 30),
                        height: 170 + (_pulseController.value * 30),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colorForName(widget.project.name).withAlpha(
                              (40 * (1 - _pulseController.value)).toInt()),
                        ),
                      ),
                      // Middle pulse ring
                      Container(
                        width: 140 + (_pulseController.value * 15),
                        height: 140 + (_pulseController.value * 15),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colorForName(widget.project.name).withAlpha(
                              (70 * (1 - _pulseController.value)).toInt()),
                        ),
                      ),
                      // Core Avatar
                      Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          color: colorForName(widget.project.name),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: colorForName(widget.project.name)
                                  .withAlpha(120),
                              blurRadius: 24,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _getProjectInitials(widget.project.name),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 38,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 28),

              Text(
                widget.project.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                '${widget.project.teamIds.length} Participants Connected',
                style: TextStyle(
                  color: Colors.white.withAlpha(180),
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 16),

              // Audio Waveform Visualizer simulation
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(7, (i) {
                  final heights = [12.0, 24.0, 36.0, 20.0, 32.0, 18.0, 10.0];
                  return AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, _) {
                      final scale = 0.5 +
                          0.5 * (((i * 0.2) + _pulseController.value) % 1.0);
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: 4,
                        height: heights[i] * scale + 6,
                        decoration: BoxDecoration(
                          color: const Color(0xFF38BDF8),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVideoGrid(List<dynamic> participants) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: GridView.builder(
        itemCount: participants.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 0.82,
        ),
        itemBuilder: (context, index) {
          final user = participants[index];
          final isMe = index == 0;
          final isCameraActive = !(isMe && _isCameraOff);

          return Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isMe
                    ? const Color(0xFF38BDF8).withAlpha(120)
                    : const Color(0xFF334155),
                width: isMe ? 1.5 : 1,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Video Background or Avatar Placeholder
                  if (isCameraActive)
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            colorForName(user.name).withAlpha(80),
                            const Color(0xFF0F172A),
                          ],
                        ),
                      ),
                      child: Center(
                        child: UserAvatar(user: user, size: 54),
                      ),
                    )
                  else
                    Container(
                      color: const Color(0xFF0F172A),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            UserAvatar(user: user, size: 48),
                            const SizedBox(height: 8),
                            Text(
                              'Camera off',
                              style: TextStyle(
                                color: Colors.white.withAlpha(140),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // User name & mic status badge
                  Positioned(
                    left: 8,
                    right: 8,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(150),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              isMe ? '${user.name} (You)' : user.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Icon(
                            (isMe && _isMuted) || (!isMe && index % 2 == 1)
                                ? Icons.mic_off
                                : Icons.mic,
                            size: 14,
                            color:
                                (isMe && _isMuted) || (!isMe && index % 2 == 1)
                                    ? Colors.redAccent
                                    : const Color(0xFF22C55E),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Flip camera icon for self tile
                  if (isMe && !_isCameraOff)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _isFrontCamera = !_isFrontCamera);
                          AppToast.info(
                            _isFrontCamera ? 'Front Camera' : 'Back Camera',
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: Colors.black.withAlpha(140),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.flip_camera_ios_outlined,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottomControls() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        border: Border(top: BorderSide(color: Color(0xFF1E293B))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Mute Button
          _ControlButton(
            icon: _isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
            label: _isMuted ? 'Unmute' : 'Mute',
            isActive: _isMuted,
            activeColor: const Color(0xFFDC2626),
            onTap: () {
              setState(() => _isMuted = !_isMuted);
              AppToast.info(
                  _isMuted ? 'Microphone muted' : 'Microphone unmuted');
            },
          ),

          // Camera Toggle Button
          _ControlButton(
            icon: _isCameraOff
                ? Icons.videocam_off_rounded
                : Icons.videocam_rounded,
            label: _isCameraOff ? 'Start Video' : 'Stop Video',
            isActive: _isCameraOff,
            activeColor: const Color(0xFFDC2626),
            onTap: () {
              setState(() {
                _isCameraOff = !_isCameraOff;
                if (!_isCameraOff) _isVideo = true;
              });
              AppToast.info(
                  _isCameraOff ? 'Camera turned off' : 'Camera turned on');
            },
          ),

          // Speaker Toggle Button
          _ControlButton(
            icon: _isSpeakerOn
                ? Icons.volume_up_rounded
                : Icons.volume_off_rounded,
            label: _isSpeakerOn ? 'Speaker' : 'Earpiece',
            isActive: _isSpeakerOn,
            onTap: () {
              setState(() => _isSpeakerOn = !_isSpeakerOn);
              AppToast.info(_isSpeakerOn ? 'Speaker on' : 'Earpiece on');
            },
          ),

          // Switch Call Mode (Voice <-> Video)
          _ControlButton(
            icon: _isVideo
                ? Icons.phone_in_talk_rounded
                : Icons.video_camera_front_rounded,
            label: _isVideo ? 'Voice' : 'Video',
            onTap: () {
              setState(() {
                _isVideo = !_isVideo;
                if (_isVideo) _isCameraOff = false;
              });
              AppToast.info(_isVideo
                  ? 'Switched to video call'
                  : 'Switched to voice call');
            },
          ),

          // End Call Button
          _ControlButton(
            icon: Icons.call_end_rounded,
            label: 'End',
            bgColor: const Color(0xFFEF4444),
            iconColor: Colors.white,
            onTap: () {
              AppToast.warning(
                  'Call ended (${_formatDuration(_secondsElapsed)})');
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isActive;
  final Color? bgColor;
  final Color? activeColor;
  final Color? iconColor;

  const _ControlButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
    this.bgColor,
    this.activeColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBg = bgColor ??
        (isActive
            ? (activeColor ?? const Color(0xFF334155))
            : const Color(0xFF1E293B));

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: effectiveBg,
                shape: BoxShape.circle,
                boxShadow: [
                  if (bgColor != null)
                    BoxShadow(
                      color: (bgColor!).withAlpha(80),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                ],
              ),
              child: Icon(
                icon,
                color: iconColor ?? Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withAlpha(200),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
