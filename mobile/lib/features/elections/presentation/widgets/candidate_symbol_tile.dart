import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../theme/app_radius.dart';

/// The election symbol picture of a candidate, on a light tile so dark symbols
/// stay readable on the dark app. Shows nothing when the candidate has none.
class CandidateSymbolTile extends StatefulWidget {
  const CandidateSymbolTile({
    super.key,
    required this.dataUri,
    this.size = 56,
    this.semanticLabel,
  });

  /// `data:image/png;base64,...` as sent by the server.
  final String? dataUri;
  final double size;
  final String? semanticLabel;

  /// Whether [dataUri] holds a picture that can be shown.
  static bool hasImage(String? dataUri) =>
      dataUri != null &&
      dataUri.startsWith('data:image/') &&
      dataUri.contains(',');

  @override
  State<CandidateSymbolTile> createState() => _CandidateSymbolTileState();
}

class _CandidateSymbolTileState extends State<CandidateSymbolTile> {
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    _decode();
  }

  @override
  void didUpdateWidget(CandidateSymbolTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dataUri != widget.dataUri) _decode();
  }

  // Decoded once, not on every rebuild.
  void _decode() {
    final uri = widget.dataUri;
    if (!CandidateSymbolTile.hasImage(uri)) {
      _bytes = null;
      return;
    }
    try {
      _bytes = base64Decode(uri!.substring(uri.indexOf(',') + 1));
    } catch (_) {
      _bytes = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _bytes;
    // No picture at all: show nothing. A picture that cannot be read still
    // gets its tile, with an icon, so the layout does not jump.
    if (!CandidateSymbolTile.hasImage(widget.dataUri)) {
      return const SizedBox.shrink();
    }

    final fallback = Icon(
      Icons.how_to_vote_rounded,
      size: widget.size * 0.45,
      color: const Color(0xFF64748B),
    );

    return Semantics(
      image: true,
      label: widget.semanticLabel,
      child: Container(
        width: widget.size,
        height: widget.size,
        padding: EdgeInsets.all(widget.size * 0.12),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F6FC),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: const Color(0xFFD7DEEA)),
        ),
        child: bytes == null
            ? Center(child: fallback)
            : Image.memory(
                bytes,
                fit: BoxFit.contain,
                gaplessPlayback: true,
                errorBuilder: (_, __, ___) => Center(child: fallback),
              ),
      ),
    );
  }
}
