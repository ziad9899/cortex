import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/speech/speech_service.dart';
import '../../core/theme.dart';
import '../../data/models/note.dart';
import '../../providers/notes_provider.dart';
import '../../providers/settings_provider.dart';
import '../widgets/tab_bar.dart';
import 'detail_screen.dart';
import 'home_screen.dart';
import 'input_screen.dart';
import 'privacy_policy_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';
import 'summary_screen.dart';
import 'voice_screen.dart';

/// Shell holds the active tab, plus full-screen overlays (input / voice / detail).
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.speech});

  final SpeechService speech;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  AppTab _active = AppTab.home;
  _Overlay _overlay = const _Overlay.none();

  void _openInput() => setState(() => _overlay = const _Overlay.input());
  void _openDetail(String id) => setState(() => _overlay = _Overlay.detail(id));
  void _openPrivacy() => setState(() => _overlay = const _Overlay.privacy());
  void _closeOverlay() => setState(() => _overlay = const _Overlay.none());

  Future<void> _deleteNote(BuildContext context, Note n) async {
    final settings = context.read<SettingsProvider>();
    final yes = await showDialog<bool>(
      context: context,
      builder: (_) => Theme(
        data: ThemeData.dark(),
        child: AlertDialog(
          backgroundColor: const Color(0xFF111111),
          title: Text(
            settings.lang == 'en' ? 'delete this note?' : 'حذف هذه الفكرة؟',
            style: AppFonts.body(
              settings.lang, settings.fontAr,
              fontSize: 15, color: AppColors.text1,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(
                settings.lang == 'en' ? 'cancel' : 'إلغاء',
                style: AppFonts.body(settings.lang, settings.fontAr, color: AppColors.text2),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                settings.lang == 'en' ? 'delete' : 'حذف',
                style: AppFonts.body(settings.lang, settings.fontAr, color: Colors.redAccent),
              ),
            ),
          ],
        ),
      ),
    );
    if (yes != true) return;
    // Resolve the provider before any await — analyzer requires we don't
    // re-read context after suspending.
    if (!mounted) return;
    // ignore: use_build_context_synchronously
    final notesProvider = context.read<NotesProvider>();
    await notesProvider.delete(n.id);
    if (!mounted) return;
    if (_overlay.kind == _OverlayKind.detail && _overlay.id == n.id) {
      _closeOverlay();
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final notesProv = context.watch<NotesProvider>();
    final notes = notesProv.notes;

    Widget body;
    switch (_active) {
      case AppTab.home:
        body = HomeScreen(
          notes: notes,
          lang: settings.lang,
          fontAr: settings.fontAr,
          userName: settings.name,
          onOpenNote: _openDetail,
          onDeleteNote: (n) => _deleteNote(context, n),
        );
        break;
      case AppTab.summary:
        body = SummaryScreen(
          notes: notes,
          lang: settings.lang,
          fontAr: settings.fontAr,
          onOpenNote: _openDetail,
        );
        break;
      case AppTab.search:
        body = SearchScreen(
          notes: notes,
          lang: settings.lang,
          fontAr: settings.fontAr,
          onOpenNote: _openDetail,
        );
        break;
      case AppTab.profile:
        body = ProfileScreen(
          notes: notes,
          lang: settings.lang,
          fontAr: settings.fontAr,
          userName: settings.name,
          onChangeLang: settings.setLang,
          onChangeName: settings.setName,
          onChangeFont: settings.setFontAr,
          onClearAll: () => context.read<NotesProvider>().clearAll(),
          onOpenPrivacy: _openPrivacy,
        );
        break;
    }

    final showTabBar = _overlay.kind == _OverlayKind.none;

    return Scaffold(
      backgroundColor: AppColors.bg,
      // Let the body extend behind the bottom bar so the gradient fade reads
      // correctly. The bar itself is laid out by the Scaffold — completely
      // isolated from whichever screen is active, which is the whole point of
      // moving it out of the body Stack.
      extendBody: true,
      bottomNavigationBar: showTabBar
          ? AppTabBar(
              active: _active,
              onChange: (t) => setState(() => _active = t),
              onAdd: _openInput,
            )
          : null,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              switchInCurve: Curves.easeOut,
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.02),
                    end: Offset.zero,
                  ).animate(anim),
                  child: child,
                ),
              ),
              child: KeyedSubtree(
                key: ValueKey(_active),
                child: body,
              ),
            ),
            if (_overlay.kind == _OverlayKind.input)
              _OverlayLayer(
                child: InputScreen(
                  lang: settings.lang,
                  fontAr: settings.fontAr,
                  pool: notes,
                  onClose: _closeOverlay,
                  onSave: (text, kind) async {
                    await context.read<NotesProvider>().add(text, kind: kind);
                    if (mounted) _closeOverlay();
                  },
                  onSwitchToVoice: () => setState(() => _overlay = const _Overlay.voice()),
                ),
              ),
            if (_overlay.kind == _OverlayKind.voice)
              _OverlayLayer(
                child: VoiceScreen(
                  lang: settings.lang,
                  fontAr: settings.fontAr,
                  speech: widget.speech,
                  onClose: _closeOverlay,
                  onSave: (text, kind) async {
                    await context.read<NotesProvider>().add(text, kind: kind);
                    if (mounted) _closeOverlay();
                  },
                ),
              ),
            if (_overlay.kind == _OverlayKind.detail)
              Builder(builder: (context) {
                final n = notesProv.byId(_overlay.id!);
                if (n == null) return const SizedBox.shrink();
                return _OverlayLayer(
                  child: DetailScreen(
                    note: n,
                    allNotes: notes,
                    lang: settings.lang,
                    fontAr: settings.fontAr,
                    onBack: _closeOverlay,
                    onOpenNote: _openDetail,
                    onDelete: () => _deleteNote(context, n),
                  ),
                );
              }),
            if (_overlay.kind == _OverlayKind.privacy)
              _OverlayLayer(
                child: PrivacyPolicyScreen(
                  lang: settings.lang,
                  fontAr: settings.fontAr,
                  onBack: _closeOverlay,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OverlayLayer extends StatelessWidget {
  const _OverlayLayer({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 320),
      switchInCurve: Curves.easeOut,
      transitionBuilder: (c, a) => FadeTransition(
        opacity: a,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.03), end: Offset.zero)
              .animate(a),
          child: c,
        ),
      ),
      child: Container(
        key: const ValueKey('overlay'),
        color: AppColors.bg,
        child: child,
      ),
    );
  }
}

enum _OverlayKind { none, input, voice, detail, privacy }

class _Overlay {
  const _Overlay._(this.kind, [this.id]);
  const _Overlay.none() : this._(_OverlayKind.none);
  const _Overlay.input() : this._(_OverlayKind.input);
  const _Overlay.voice() : this._(_OverlayKind.voice);
  const _Overlay.detail(String id) : this._(_OverlayKind.detail, id);
  const _Overlay.privacy() : this._(_OverlayKind.privacy);

  final _OverlayKind kind;
  final String? id;
}
