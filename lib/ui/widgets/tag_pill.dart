import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/models/note.dart';
import '../tags.dart';
import 'tag_glyph.dart';

class TagPill extends StatelessWidget {
  const TagPill({super.key, required this.kind, required this.lang});

  final NoteKind kind;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final meta = kTagMeta[kind]!;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(8, 3, 9, 3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TagGlyph(kind: kind, size: 8, opacity: 0.85),
          const SizedBox(width: 6),
          Text(
            meta.label(lang),
            style: AppFonts.body(
              lang,
              'IBM Plex Sans Arabic',
              fontSize: 11,
              fontWeight: FontWeight.w400,
              color: Colors.white.withValues(alpha: 0.78),
              letterSpacing: lang == 'en' ? 0.4 : 0,
            ),
          ),
        ],
      ),
    );
  }
}
