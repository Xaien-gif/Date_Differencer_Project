import 'dart:async';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'thumbnail_client.dart';

/// Loads one card thumbnail (injectable in tests).
typedef ThumbnailLoadFn = Future<Uint8List?> Function(
  String uriString, {
  required bool isVideo,
});

/// V3.2 compact 64dp x 64dp rounded-square micro-thumbnail shown at the
/// left of a preview card header. The native side already downsamples to
/// <= 180px; `cacheWidth: 180` additionally caps the decoded bitmap the
/// engine keeps. While loading a faint placeholder icon shows; a null /
/// unreadable source shows the clean fallback icon. Loaded videos carry a
/// centered translucent Play badge; photos stay clean. Display only — the
/// URI never leaves Zone 3 except as this thumbnail request.
class PlanCardThumbnail extends StatefulWidget {
  final String uriString;
  final bool isVideo;
  final ThumbnailLoadFn? loader;

  const PlanCardThumbnail({
    super.key,
    required this.uriString,
    required this.isVideo,
    this.loader,
  });

  @override
  State<PlanCardThumbnail> createState() => _PlanCardThumbnailState();
}

class _PlanCardThumbnailState extends State<PlanCardThumbnail> {
  Uint8List? _bytes;
  bool _failed = false;
  bool _decodeFailed = false;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _startLoad();
  }

  @override
  void didUpdateWidget(PlanCardThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.uriString != widget.uriString ||
        oldWidget.isVideo != widget.isVideo) {
      _startLoad();
    }
  }

  void _startLoad() {
    final generation = ++_generation;
    _bytes = null;
    _failed = false;
    _decodeFailed = false;
    unawaited(_load(generation));
  }

  Future<void> _load(int generation) async {
    final loader = widget.loader ?? ThumbnailClient.instance.load;
    Uint8List? bytes;
    try {
      bytes = await loader(widget.uriString, isVideo: widget.isVideo);
    } catch (_) {
      bytes = null;
    }
    if (!mounted || generation != _generation) return;
    setState(() {
      _bytes = bytes;
      _failed = bytes == null;
    });
  }

  IconData get _icon =>
      widget.isVideo ? Icons.videocam_outlined : Icons.image_outlined;

  @override
  Widget build(BuildContext context) {
    final bytes = _bytes;
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: bytes != null ? _loadedImage(bytes) : _placeholderIcon(),
      ),
    );
  }

  /// Loaded image. Videos get a centered translucent Play badge over the
  /// frame; photos stay clean, and a decode-error placeholder never gets
  /// the badge (guarded by [_decodeFailed]).
  Widget _loadedImage(Uint8List bytes) {
    final image = Image.memory(
      bytes,
      width: 64,
      height: 64,
      fit: BoxFit.cover,
      cacheWidth: 180,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && !_decodeFailed) {
            setState(() => _decodeFailed = true);
          }
        });
        return _placeholderIcon();
      },
    );
    if (!widget.isVideo || _decodeFailed) return image;
    return Stack(
      fit: StackFit.expand,
      children: [
        image,
        // Left pad optically centers the play triangle in its circle.
        Center(
          child: Container(
            width: 26,
            height: 26,
            decoration: const BoxDecoration(
              color: Colors.black54,
              shape: BoxShape.circle,
            ),
            child: const Padding(
              padding: EdgeInsets.only(left: 2),
              child: Icon(
                Icons.play_arrow_rounded,
                size: 18,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _placeholderIcon() {
    return Center(
      child: Icon(
        _icon,
        size: 20,
        color: _failed ? Colors.grey.shade600 : Colors.grey.shade400,
      ),
    );
  }
}
