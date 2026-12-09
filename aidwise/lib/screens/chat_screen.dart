import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/theme.dart';
import '../core/widgets.dart';
import '../core/chat_animations.dart';
import '../data/chat_service.dart';
import '../data/app_state.dart';
import '../data/local_assistant.dart';
import '../data/assistant_language.dart';
import '../data/easter_egg_service.dart';
import '../widgets/floating_hearts.dart';
import '../data/project_links.dart';
import '../data/guide_repository.dart';
import 'campus_clinic_screen.dart';
import 'shell.dart';
import 'first_aid_steps_screen.dart';

export '../data/chat_service.dart' show ChatStore;

final _entranceClock = Stopwatch()..start();
int? _lastEntrance;
int? _lastFarewell;
bool _openingChat = false;
void Function(String)? _openGuideInChat;
DateTime? _lastChatExit;

Future<void> openChat(
  BuildContext context, {
  String? guideId,
  String? bodyPart,
}) async {
  if (_openingChat) {
    ShellScope.maybeOf(context)?.returnToChat();
    if (guideId != null) _openGuideInChat?.call(guideId);
    return;
  }
  _openingChat = true;
  try {
    final now = _entranceClock.elapsedMilliseconds;
    if (!MediaQuery.disableAnimationsOf(context) &&
        (_lastEntrance == null || now - _lastEntrance! >= 20000)) {
      _lastEntrance = now;
      await showGeneralDialog<void>(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.black26,
        transitionDuration: Duration.zero,
        pageBuilder: (_, _, _) => const ChatEntrance(),
      );
    }
    if (!context.mounted) return;
    await Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (_) => ChatScreen(guideId: guideId, bodyPart: bodyPart),
      ),
    );
  } finally {
    _openingChat = false;
  }
}

class ChatScreen extends StatefulWidget {
  final String? guideId;
  final String? bodyPart;
  const ChatScreen({super.key, this.guideId, this.bodyPart});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with WidgetsBindingObserver {
  static const _suggestions = [
    'What is a sprain?',
    'How do I care for a minor cut?',
    'What should I do for a nosebleed?',
    'When should someone seek medical help?',
  ];
  static const _filSuggestions = [
    'Ano ang sprain o pilay?',
    'Ano ang gagawin sa maliit na sugat?',
    'Ano ang gagawin kung dumudugo ang ilong?',
    'Kailan dapat humingi ng tulong sa doktor?',
  ];
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _scaffold = GlobalKey<ScaffoldState>();
  final _speech = SpeechToText();
  final _store = ChatStore.instance;
  bool _listening = false;
  bool _busy = false;
  bool _ready = false;
  bool _loadFailed = false;
  bool _leaving = false;
  bool _openingShortcut = false;
  int _epoch = 0;
  String? _replyTo;
  bool _replyFromUser = false;
  int? _replyIndex;
  bool _showDown = false;
  bool _holdLongReply = false;
  final _longReplyKey = GlobalKey();
  bool _followLatest = true;
  bool _manualScroll = false;
  String _partial = '';
  bool _fil = false;
  bool _changingLanguage = false;
  bool _autoSent = false;
  int _heartRun = 0;
  bool _showHearts = false;
  String tr(String en, String fil) => _fil ? fil : en;
  Future<void> _changeLanguage() async {
    if (_changingLanguage || _busy || !_ready) return;
    final next = !_fil;
    if (!await confirmAction(
      context,
      tr('Change chatbot language?', 'Palitan ang wika ng chatbot?'),
      next
          ? 'Switch Mr. P. Wise to Filipino? The rest of AidWise will stay unchanged.'
          : 'Gamitin ang English para kay Mr. P. Wise? Hindi magbabago ang wika ng ibang pahina.',
      tr('Confirm', 'Kumpirmahin'),
    )) {
      return;
    }
    if (!mounted || _busy) return;
    setState(() => _changingLanguage = true);
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('assistant_filipino', next);
    if (mounted) {
      setState(() {
        _fil = next;
        _changingLanguage = false;
      });
    }
  }

  bool get _available => _ready && !_changingLanguage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scroll.addListener(_onScroll);
    _openGuideInChat = _sendGuidePrompt;
    unawaited(_initHistory());
  }

  Future<void> _initHistory() async {
    if (mounted && _loadFailed) setState(() => _loadFailed = false);
    try {
      await AssistantLanguage.load();
      await EasterEggService.load();
      await _store.init();
      final prefs = await SharedPreferences.getInstance();
      final previousExit = _lastChatExit;
      if (ChatStore.shouldStartNewChat(previousExit, DateTime.now())) {
        _store.newChat();
      }
      if ((widget.bodyPart != null || widget.guideId != null) && !_autoSent) {
        _store.newChat();
      }
      if (!mounted) return;
      setState(() {
        _fil = prefs.getBool('assistant_filipino') ?? false;
        _ready = true;
      });
      _toBottom(force: true);
      if (widget.guideId != null && !_autoSent) {
        _autoSent = true;
        final guide = GuideRepository.instance.injury(widget.guideId!);
        if (guide != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _sendGuidePrompt(guide.id);
          });
        }
      } else if (widget.bodyPart != null && !_autoSent) {
        _autoSent = true;
        final part = widget.bodyPart!;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            unawaited(
              _send(
                tr(
                  'Help me find a first-aid guide for $part.',
                  'Tulungan mo akong maghanap ng first-aid guide para sa $part.',
                ),
              ),
            );
          }
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loadFailed = true);
        _notice('Unable to load the offline assistant. Please retry.');
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      unawaited(_speech.cancel());
      if (mounted) setState(() => _listening = false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _epoch++;
    _lastChatExit = DateTime.now();
    _openGuideInChat = null;
    unawaited(_speech.cancel());
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _notice(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final show = _scroll.position.extentAfter > 80;
    if (show != _showDown && mounted) setState(() => _showDown = show);
  }

  void _toBottom({bool force = false}) {
    if (!force && (_holdLongReply || !_followLatest)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      if (force || (!_holdLongReply && _followLatest)) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
      _onScroll();
    });
  }

  void _showReplyStart() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          !_scroll.hasClients ||
          !_holdLongReply ||
          _followLatest ||
          _manualScroll) {
        return;
      }
      final target = _longReplyKey.currentContext;
      if (target != null) {
        unawaited(
          Scrollable.ensureVisible(
            target,
            alignment: 0,
            duration: Duration.zero,
          ),
        );
      }
      _onScroll();
    });
  }

  void _jumpLatest() {
    _holdLongReply = false;
    _followLatest = true;
    if (!_scroll.hasClients) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
    } else {
      unawaited(
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 340),
          curve: Curves.easeOutCubic,
        ),
      );
    }
  }

  void _cancelRequest() {
    _epoch++;
    if (mounted) {
      setState(() {
        _busy = false;
        _partial = '';
      });
    }
  }

  void _sendGuidePrompt(String guideId) {
    final guide = GuideRepository.instance.injury(guideId);
    if (guide == null || !mounted || !_available || _busy) return;
    unawaited(
      _send(
        tr(
          'Give me a simpler explanation of the first-aid steps for ${guide.name}.',
          'Bigyan mo ako ng mas simpleng paliwanag ng first-aid steps para sa ${guide.name}.',
        ),
        requestedGuideId: guide.id,
      ),
    );
  }

  Future<void> _send(String raw, {String? requestedGuideId}) async {
    final text = raw.trim();
    if (!_available || text.isEmpty || _busy || _leaving) return;
    if (text.length > 1800) {
      _notice(
        tr(
          'Keep your message under 1,800 characters.',
          'Paikliin ang mensahe sa 1,800 character.',
        ),
      );
      return;
    }
    final reply = _replyTo;
    final referenceIndex = reply == null ? null : _replyIndex;
    final referenceFromUser = reply == null ? null : _replyFromUser;
    _holdLongReply = false;
    _followLatest = true;
    _manualScroll = false;
    final epoch = ++_epoch;
    final generation = _store.generation;
    _input.clear();
    unawaited(_speech.cancel());
    setState(() {
      _busy = true;
      _listening = false;
      _replyTo = null;
      _partial = '';
    });
    bool valid() =>
        mounted && epoch == _epoch && generation == _store.generation;
    try {
      await _store.add(
        ChatMessage(
          text,
          fromUser: true,
          reference: reply,
          referenceIndex: referenceIndex,
          referenceFromUser: referenceFromUser,
        ),
      );
      if (!valid()) return;
      _toBottom(force: true);
      final assistant = LocalAssistant(GuideRepository.instance);
      final result = assistant.answer(
        List.of(_store.messages),
        filipino: _fil,
        kit: AppState.instance.kitItems,
        initialGuideId: requestedGuideId,
      );
      final answer = result.text;
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || !valid()) {
        return;
      }
      _holdLongReply = answer.length > 350;
      _followLatest = !_holdLongReply;
      if (!MediaQuery.disableAnimationsOf(context) && !result.immediate) {
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted || !valid()) {
          return;
        }
        final length = answer.runes.length;
        if (length > 180) {
          final chunks = RegExp(r'\S+\s*|\s+')
              .allMatches(answer)
              .map((m) => m[0]!)
              .toList();
          final stride = (chunks.length / 32).ceil().clamp(1, 1000).toInt();
          final buffer = StringBuffer();
          for (var start = 0; start < chunks.length; start += stride) {
            if (!valid()) return;
            buffer.writeAll(chunks.skip(start).take(stride));
            setState(() => _partial = buffer.toString());
            if (_holdLongReply) {
              _showReplyStart();
            } else {
              _toBottom();
            }
            await Future<void>.delayed(const Duration(milliseconds: 30));
          }
        } else {
          final chars = answer.runes.toList();
          final stride = (length / 48).ceil().clamp(2, 100).toInt();
          for (var end = stride; end < chars.length; end += stride) {
            if (!valid()) return;
            setState(() => _partial = String.fromCharCodes(chars.take(end)));
            _toBottom();
            await Future<void>.delayed(const Duration(milliseconds: 30));
          }
        }
      }
      if (!valid()) return;
      setState(() => _partial = '');
      await _store.add(
        ChatMessage(
          answer,
          fromUser: false,
          guideId: result.guideId,
          clinic: result.clinic,
          links: result.links,
        ),
      );
      if (_holdLongReply) _showReplyStart();
      if (result.extraMessage != null) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
        if (!valid()) return;
        await _store.add(ChatMessage(result.extraMessage!, fromUser: false));
        if (mounted && valid() && !MediaQuery.disableAnimationsOf(context)) {
          final run = ++_heartRun;
          setState(() => _showHearts = true);
          unawaited(
            Future<void>.delayed(const Duration(seconds: 8), () {
              if (mounted && run == _heartRun) {
                setState(() => _showHearts = false);
              }
            }),
          );
        }
      }
    } catch (_) {
      if (valid()) {
        _notice(
          tr(
            'Reply interrupted. Try again or use the offline guides. For urgent injuries, seek help now.',
            'Naputol ang sagot. Subukan muli o buksan ang offline guide. Kung malala ang sugat, humingi agad ng tulong.',
          ),
        );
      }
    } finally {
      if (mounted && epoch == _epoch) {
        setState(() {
          _busy = false;
          _partial = '';
        });
        _toBottom();
      }
    }
  }

  Future<void> _mic() async {
    if (!_available || _busy) return;
    if (_speech.isListening) {
      await _speech.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }
    try {
      final available = await _speech.initialize(
        onStatus: (status) {
          if (mounted && (status == 'done' || status == 'notListening')) {
            setState(() => _listening = false);
          }
        },
        onError: (_) {
          if (mounted) setState(() => _listening = false);
        },
      );
      if (!mounted || !_available) return;
      if (!available) {
        _notice(
          tr(
            'Speech recognition is unavailable. Check microphone permission.',
            'Hindi magamit ang voice input. Tingnan ang pahintulot sa microphone.',
          ),
        );
        return;
      }
      final locales = await _speech.locales();
      if (!mounted || !_available) return;
      final matches = locales.where((l) {
        final id = l.localeId.toLowerCase();
        return _fil
            ? id.startsWith('fil') || id.startsWith('tl')
            : id.startsWith('en');
      }).toList();
      if (matches.isEmpty) {
        _notice(
          tr(
            'This speech language is unavailable on your device.',
            'Hindi suportado ng phone ang wikang ito sa voice input.',
          ),
        );
        return;
      }
      final prefix = _input.text.trim();
      setState(() => _listening = true);
      await _speech.listen(
        listenOptions: SpeechListenOptions(
          localeId: matches.first.localeId,
          listenFor: const Duration(seconds: 30),
        ),
        onResult: (result) {
          if (!mounted || !_available) return;
          final combined = [
            prefix,
            result.recognizedWords,
          ].where((s) => s.isNotEmpty).join(' ');
          _input.value = TextEditingValue(
            text: combined,
            selection: TextSelection.collapsed(offset: combined.length),
          );
          if (result.finalResult) setState(() => _listening = false);
        },
      );
    } catch (_) {
      if (mounted) {
        setState(() => _listening = false);
        _notice(
          tr(
            'Voice input unavailable. You can still type offline.',
            'Hindi magamit ang voice input. Puwede ka pa ring mag-type kahit offline.',
          ),
        );
      }
    }
  }

  Future<void> _confirmNewChat() async {
    if (!await confirmAction(
      context,
      tr('Start a new chat?', 'Magsimula ng bagong chat?'),
      tr(
        'Your current conversation will stay in chat history.',
        'Mananatili sa history ang chat na ito.',
      ),
      tr('New Chat', 'Bagong Chat'),
    )) {
      return;
    }
    if (mounted) _newChat();
  }

  void _newChat() {
    _cancelRequest();
    unawaited(_speech.cancel());
    _store.newChat();
    _holdLongReply = false;
    _followLatest = true;
    _manualScroll = false;
    _showDown = false;
    _heartRun++;
    _showHearts = false;
    _input.clear();
    setState(() {
      _replyTo = null;
      _listening = false;
    });
  }

  Future<void> _leave() async {
    if (_leaving) return;
    _leaving = true;
    FocusManager.instance.primaryFocus?.unfocus();
    _cancelRequest();
    unawaited(_speech.cancel());
    final now = _entranceClock.elapsedMilliseconds;
    if (!MediaQuery.disableAnimationsOf(context) &&
        (_lastFarewell == null || now - _lastFarewell! >= 20000)) {
      _lastFarewell = now;
      await showGeneralDialog<void>(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.black26,
        transitionDuration: Duration.zero,
        pageBuilder: (_, _, _) => const ChatFarewell(),
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  Widget _header(BuildContext context) => Container(
    padding: EdgeInsets.fromLTRB(
      context.u(10),
      context.u(12),
      context.u(8),
      context.u(12),
    ),
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: context.palette.border)),
    ),
    child: Row(
      children: [
        InkResponse(
          onTap: _leave,
          radius: 24,
          child: Padding(
            padding: EdgeInsets.all(context.u(8)),
            child: Icon(
              Icons.arrow_back_rounded,
              size: context.u(24),
              color: context.palette.text,
            ),
          ),
        ),
        SizedBox(width: context.u(6)),
        Container(
          width: context.u(40),
          height: context.u(40),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: context.palette.redSoft,
            shape: BoxShape.circle,
          ),
          child: const Balloon(size: 16),
        ),
        SizedBox(width: context.u(6)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Mr. P. Wise', style: AppText.heading(context, 18)),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  tr(
                    'Your First-Aid Learning Companion',
                    'Kasama mo sa pag-aaral ng first aid',
                  ),
                  maxLines: 1,
                  style: AppText.body(context, 10.5),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          width: context.u(42),
          height: context.u(42),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Material(
                elevation: 0,
                shadowColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                shape: CircleBorder(
                  side: BorderSide(color: context.palette.border),
                ),
                color: context.palette.surface,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _ready && !_busy && !_changingLanguage
                      ? _changeLanguage
                      : null,
                  child: SizedBox.expand(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.translate_rounded,
                          size: context.u(16),
                          color: context.palette.red,
                        ),
                        Text(
                          _fil ? 'FIL' : 'ENG',
                          style: AppText.body(context, 9, w: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (_changingLanguage)
                const Positioned.fill(
                  child: IgnorePointer(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Chat history',
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => _scaffold.currentState?.openEndDrawer(),
        ),
      ],
    ),
  );

  Widget _welcome(BuildContext context) => ListView(
    controller: _scroll,
    padding: EdgeInsets.fromLTRB(
      context.u(24),
      context.u(28),
      context.u(24),
      context.u(16),
    ),
    children: [
      Center(child: Balloon(size: 36)),
      SizedBox(height: context.u(14)),
      Center(
        child: Text(
          tr("Hi! I'm Mr. P. Wise", 'Hello! Ako si Mr. P. Wise.'),
          style: AppText.heading(context, 22, w: FontWeight.w600),
        ),
      ),
      SizedBox(height: context.u(12)),
      Text(
        tr(
          'Mr. P. Wise provides educational information only and does not replace professional medical advice. For serious injuries or emergencies, seek immediate medical assistance. Do not share personal details.',
          'Gabay sa pag-aaral lang si Mr. P. Wise. Hindi siya kapalit ng doktor. Kung malala ang sugat o may emergency, humingi agad ng tulong medikal. Huwag magbigay ng personal na detalye.',
        ),
        textAlign: TextAlign.center,
        style: AppText.body(
          context,
          11.5,
          w: FontWeight.w600,
          color: context.palette.textSoft,
          height: 1.5,
        ),
      ),
      SizedBox(height: context.u(24)),
      Text(
        tr(
          'A little curiosity is a great start',
          'Magandang simula ang pagtatanong',
        ),
        style: AppText.body(
          context,
          12.5,
          w: FontWeight.w700,
          color: context.palette.textSoft,
        ),
      ),
      SizedBox(height: context.u(10)),
      for (final s in _fil ? _filSuggestions : _suggestions)
        Padding(
          padding: EdgeInsets.only(bottom: context.u(10)),
          child: TapCard(
            color: context.palette.white,
            radius: 14,
            border: Border.all(color: context.palette.border),
            padding: EdgeInsets.symmetric(
              horizontal: context.u(16),
              vertical: context.u(15),
            ),
            onTap: () => _send(s),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    s,
                    style: AppText.body(
                      context,
                      14,
                      w: FontWeight.w700,
                      color: context.palette.text,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.red,
                  size: context.u(18),
                ),
              ],
            ),
          ),
        ),
    ],
  );

  Future<void> _openShortcut(Widget page, int tab, String title) async {
    if (_openingShortcut || _leaving) return;
    _openingShortcut = true;
    try {
      FocusManager.instance.primaryFocus?.unfocus();
      final generation = _store.generation;
      final confirmed = await confirmAction(
        context,
        tr('Open $title?', 'Buksan ang $title?'),
        tr(
          'You can return to this conversation by pressing Back.',
          'Pindutin ang Back para bumalik sa chat na ito.',
        ),
        tr('Open', 'Buksan'),
      );
      if (!mounted ||
          !confirmed ||
          _leaving ||
          generation != _store.generation) {
        return;
      }
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AppShell(shortcut: page, initialTab: tab),
        ),
      );
      if (!mounted) return;
      if (generation != _store.generation) {
        _cancelRequest();
        _input.clear();
        _replyTo = null;
      }
      setState(() {});
    } finally {
      _openingShortcut = false;
    }
  }

  Future<void> _openProjectLink(String id) async {
    final url = aidWiseLinks[id];
    if (url == null) return;
    final name = id == 'github'
        ? 'Source Code on GitHub'
        : id == 'releases'
        ? 'GitHub Releases'
        : 'Official Website';
    if (await confirmAction(
          context,
          'Open $name?',
          'This opens an external page and requires internet access.',
          'Open',
        ) &&
        mounted) {
      await openUri(Uri.parse(url));
    }
  }

  Widget _bubble(BuildContext context, ChatMessage m) {
    if (m.fromUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.78,
          ),
          margin: EdgeInsets.only(bottom: context.u(14)),
          padding: EdgeInsets.symmetric(
            horizontal: context.u(16),
            vertical: context.u(13),
          ),
          decoration: BoxDecoration(
            color: AppColors.red,
            borderRadius: BorderRadius.circular(context.u(18)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (m.reference != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    m.reference!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ),
              Text(
                m.text,
                style: TextStyle(
                  inherit: false,
                  fontSize: context.u(14.5),
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                  height: 1.4,
                  fontFamily: 'Roboto',
                ),
              ),
            ],
          ),
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.only(bottom: context.u(14)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: context.u(4), right: context.u(8)),
            child: Container(
              width: context.u(30),
              height: context.u(30),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: context.palette.redSoft,
                shape: BoxShape.circle,
              ),
              child: const Balloon(size: 14),
            ),
          ),
          Flexible(
            child: Container(
              padding: EdgeInsets.all(context.u(16)),
              decoration: BoxDecoration(
                color: context.palette.surface,
                borderRadius: BorderRadius.circular(context.u(18)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mr. P. Wise',
                    style: AppText.body(
                      context,
                      12,
                      w: FontWeight.w700,
                      color: context.palette.red,
                    ),
                  ),
                  SizedBox(height: context.u(8)),
                  _AnswerText(text: m.text),
                  for (final link in m.links.toSet())
                    if (aidWiseLinks.containsKey(link))
                      TextButton.icon(
                        onPressed: () => _openProjectLink(link),
                        icon: Icon(
                          link == 'github'
                              ? Icons.code_rounded
                              : link == 'releases'
                              ? Icons.system_update_alt_rounded
                              : Icons.language_rounded,
                        ),
                        label: Text(
                          link == 'github'
                              ? tr(
                                  'Source Code on GitHub',
                                  'Source code sa GitHub',
                                )
                              : link == 'releases'
                              ? tr(
                                  'Check releases on GitHub',
                                  'Tingnan ang releases sa GitHub',
                                )
                              : tr('Official Website', 'Official website'),
                        ),
                      ),
                  if (m.guideId != null &&
                      GuideRepository.instance.injury(m.guideId!) != null)
                    TextButton.icon(
                      onPressed: () => _openShortcut(
                        FirstAidStepsScreen(
                          injury: GuideRepository.instance.injury(m.guideId!)!,
                        ),
                        AppShellState.guide,
                        tr('First-aid guide', 'Gabay sa first aid'),
                      ),
                      icon: const Icon(Icons.menu_book_outlined),
                      label: Text(
                        tr('View first-aid guide', 'Tingnan ang gabay'),
                      ),
                    ),
                  if (m.clinic)
                    TextButton.icon(
                      onPressed: () => _openShortcut(
                        const CampusClinicScreen(showBack: false),
                        AppShellState.emergency,
                        tr('Emergency', 'Emergency'),
                      ),
                      icon: const Icon(Icons.local_hospital_outlined),
                      label: Text(tr('Campus Clinic', 'School clinic')),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _conversation(BuildContext context, List<ChatMessage> msgs) {
    final visible = [
      ...msgs,
      if (_partial.isNotEmpty) ChatMessage(_partial, fromUser: false),
    ];
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n is ScrollStartNotification && n.dragDetails != null) {
          _manualScroll = true;
          _followLatest = false;
        }
        return false;
      },
      child: NotificationListener<ScrollMetricsNotification>(
        onNotification: (_) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _onScroll();
          });
          return false;
        },
        child: SingleChildScrollView(
          key: const ValueKey('conversation'),
          controller: _scroll,
          padding: EdgeInsets.fromLTRB(
            context.u(24),
            context.u(16),
            context.u(24),
            context.u(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var index = 0; index < visible.length; index++)
                KeyedSubtree(
                  key:
                      _holdLongReply &&
                          index == visible.length - 1 &&
                          !visible[index].fromUser
                      ? _longReplyKey
                      : ValueKey('message-$index'),
                  child: _partial.isNotEmpty && index == visible.length - 1
                      ? _bubble(context, visible[index])
                      : _SwipeReply(
                          fromUser: visible[index].fromUser,
                          onReply: () {
                            if (_available) {
                              setState(() {
                                _replyTo = visible[index].text;
                                _replyFromUser = visible[index].fromUser;
                                _replyIndex = index;
                              });
                            }
                          },
                          child: _bubble(context, visible[index]),
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _composer(BuildContext context) => Container(
    padding: EdgeInsets.fromLTRB(
      context.u(16),
      context.u(8),
      context.u(16),
      context.u(8),
    ),
    decoration: BoxDecoration(
      color: context.palette.white,
      border: Border(top: BorderSide(color: context.palette.border)),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_replyTo != null)
          Row(
            children: [
              Container(width: 3, height: 36, color: AppColors.red),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _replyFromUser
                          ? tr(
                              'Replying to your message',
                              'Sagot sa mensahe mo',
                            )
                          : tr(
                              'Replying to Mr. P. Wise',
                              'Sagot kay Mr. P. Wise',
                            ),
                      style: AppText.body(
                        context,
                        12,
                        color: context.palette.red,
                        w: FontWeight.w600,
                      ),
                    ),
                    Text(
                      _replyTo!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(context, 12),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _replyTo = null),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
        if (_listening)
          Text(
            tr(
              'Listening… tap mic to stop',
              'Nakikinig… pindutin ang mic para tumigil',
            ),
            style: AppText.body(context, 12, color: context.palette.red),
          ),
        Row(
          children: [
            Expanded(
              child: Container(
                constraints: BoxConstraints(minHeight: context.u(52)),
                padding: EdgeInsets.only(
                  left: context.u(18),
                  right: context.u(4),
                ),
                decoration: BoxDecoration(
                  color: context.palette.surface,
                  borderRadius: BorderRadius.circular(context.u(26)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _input,
                        enabled: _available,
                        minLines: 1,
                        maxLines: 4,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (value) => _send(value),
                        style: AppText.body(
                          context,
                          14,
                          color: context.palette.text,
                        ),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          hintText: _available
                              ? tr(
                                  'Ask Mr. P. Wise',
                                  'Magtanong kay Mr. P. Wise',
                                )
                              : tr(
                                  'Chat unavailable',
                                  'Hindi magamit ang chat',
                                ),
                          hintStyle: AppText.body(
                            context,
                            14,
                            color: context.palette.textMute,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: _listening ? 'Stop listening' : 'Voice input',
                      onPressed: _available && !_busy ? _mic : null,
                      icon: Icon(
                        _listening ? Icons.mic_rounded : Icons.mic_none_rounded,
                        color: _available
                            ? AppColors.red
                            : context.palette.textMute,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: context.u(10)),
            Material(
              color: _available && !_busy
                  ? AppColors.red
                  : context.palette.surface,
              shape: const CircleBorder(),
              child: IconButton(
                tooltip: 'Send',
                onPressed: _available && !_busy
                    ? () => _send(_input.text)
                    : null,
                icon: Icon(
                  Icons.arrow_upward_rounded,
                  color: _available && !_busy
                      ? Colors.white
                      : context.palette.textMute,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: context.u(6)),
        Text(
          'Powered by AidWise',
          style: AppText.body(
            context,
            12,
            w: FontWeight.w700,
            color: context.palette.textSoft,
          ),
        ),
      ],
    ),
  );

  String _threadTitle(ChatThread thread) {
    for (final message in thread.messages) {
      if (message.guideId != null) {
        final guide = GuideRepository.instance.injury(message.guideId!);
        if (guide != null) return guide.name;
      }
    }
    for (final message in thread.messages.where((m) => m.fromUser)) {
      final text = LocalAssistant.normalize(message.text);
      final parts = AssistantLanguage.bodyParts.entries
          .where((e) => LocalAssistant.any(text, e.value))
          .toList();
      final types = AssistantLanguage.injuryTypes.entries
          .where((e) => LocalAssistant.any(text, e.value))
          .toList();
      if (parts.isNotEmpty && types.isNotEmpty) {
        final area =
            AssistantLanguage.bodyPartNames[parts.first.key] ?? parts.first.key;
        return '$area: ${types.first.key.replaceAll('-', ' ')}';
      }
      if (parts.isNotEmpty) {
        return AssistantLanguage.bodyPartNames[parts.first.key] ??
            parts.first.key;
      }
      if (types.isNotEmpty) return types.first.key.replaceAll('-', ' ');
      if (AssistantLanguage.isVersionQuestion(text)) {
        return tr('App version', 'Bersyon ng app');
      }
    }
    for (final message in thread.messages.where((m) => m.fromUser)) {
      final text = LocalAssistant.normalize(message.text);
      final intent = AssistantLanguage.match(text, injury: false);
      if (intent != null &&
          const {
            'greeting',
            'how_are_you',
            'thanks',
            'ack',
            'farewell',
            'positive',
            'negative',
          }.contains(intent.id)) {
        continue;
      }
      final raw = message.text.trim();
      if (raw.isNotEmpty) {
        return raw.length > 52 ? '${raw.substring(0, 52)}…' : raw;
      }
    }
    return tr('Casual conversation', 'Kumustahan');
  }

  Widget _history(BuildContext context) => Drawer(
    child: SafeArea(
      child: Column(
        children: [
          ListTile(
            title: Text(
              tr('Chat History', 'History ng chat'),
              style: AppText.heading(context, 19),
            ),
            trailing: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close),
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: _store,
              builder: (context, _) {
                final threads = _store.threads;
                if (threads.isEmpty) {
                  return Center(
                    child: Text(tr('No conversations yet.', 'Wala pang chat.')),
                  );
                }
                return ListView.builder(
                  itemCount: threads.length,
                  itemBuilder: (context, index) {
                    final thread = threads[index];
                    return ListTile(
                      selected: _store.activeId == thread.id,
                      leading: const Icon(Icons.chat_bubble_outline),
                      title: Text(
                        _threadTitle(thread),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(
                          context,
                          12.5,
                          w: FontWeight.w600,
                          color: context.palette.text,
                        ),
                      ),
                      onTap: () {
                        _cancelRequest();
                        unawaited(_speech.cancel());
                        _input.clear();
                        _store.select(thread.id);
                        setState(() {
                          _replyTo = null;
                          _listening = false;
                          _holdLongReply = false;
                          _followLatest = true;
                          _manualScroll = false;
                        });
                        Navigator.pop(context);
                        _toBottom(force: true);
                      },
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                MaterialLocalizations.of(context)
                                    .formatShortDate(thread.created.toLocal()),
                                style: AppText.body(
                                  context,
                                  10,
                                  color: context.palette.textMute,
                                ),
                              ),
                              Text(
                                MaterialLocalizations.of(context)
                                    .formatTimeOfDay(
                                      TimeOfDay.fromDateTime(
                                        thread.created.toLocal(),
                                      ),
                                      alwaysUse24HourFormat: false,
                                    ),
                                style: AppText.body(
                                  context,
                                  10,
                                  color: context.palette.textMute,
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            tooltip: tr('Delete chat', 'Burahin ang chat'),
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () async {
                              if (!await confirmAction(
                                context,
                                tr(
                                  'Delete chat “${_threadTitle(thread)}”?',
                                  'Burahin ang chat na “${_threadTitle(thread)}”?',
                                ),
                                tr(
                                  'This removes the conversation from your chat history.',
                                  'Mabubura ang pag-uusap na ito sa chat history.',
                                ),
                                tr('Delete', 'Burahin'),
                              )) {
                                return;
                              }
                              if (!mounted) return;
                              if (_store.activeId == thread.id) _newChat();
                              await _store.delete(thread.id);
                            },
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
          ListenableBuilder(
            listenable: _store,
            builder: (context, _) => Padding(
              padding: EdgeInsets.all(context.u(12)),
              child: TextButton.icon(
                onPressed: _store.threads.isEmpty
                    ? null
                    : () async {
                        if (!await confirmAction(
                          context,
                          tr('Delete all chats?', 'Burahin lahat ng chat?'),
                          tr(
                            'This removes all conversations from your chat history. This cannot be undone.',
                            'Mabubura lahat ng chat history. Hindi na ito maibabalik.',
                          ),
                          tr('Delete all', 'Burahin lahat'),
                        )) {
                          return;
                        }
                        if (!mounted) return;
                        _newChat();
                        await _store.clear();
                      },
                icon: const Icon(Icons.delete_sweep_outlined),
                label: Text(tr('Delete all chats', 'Burahin lahat ng chat')),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && !(_scaffold.currentState?.isEndDrawerOpen ?? false)) {
        unawaited(_leave());
      }
    },
    child: Scaffold(
      key: _scaffold,
      endDrawer: _history(context),
      body: SafeArea(
        child: Stack(
          children: [
            ContentColumn(
              child: Column(
                children: [
                  _header(context),
                  Center(
                    child: TextButton.icon(
                      onPressed: _ready ? _confirmNewChat : null,
                      icon: const Icon(Icons.add_rounded),
                      label: Text(tr('New Chat', 'Bagong Chat')),
                    ),
                  ),
                  Expanded(
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: ListenableBuilder(
                            listenable: _store,
                            builder: (context, _) {
                              if (_loadFailed) {
                                return Center(
                                  child: TextButton(
                                    onPressed: _initHistory,
                                    child: const Text(
                                      'Retry loading assistant',
                                    ),
                                  ),
                                );
                              }
                              if (!_ready) {
                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              }
                              final msgs = _store.messages;
                              return msgs.isEmpty
                                  ? _welcome(context)
                                  : _conversation(context, msgs);
                            },
                          ),
                        ),
                        if (_showDown && _store.messages.isNotEmpty)
                          Positioned(
                            bottom: context.u(8),
                            left: 0,
                            right: 0,
                            child: Center(
                              child: Material(
                                color: context.palette.redSoft,
                                shape: const CircleBorder(),
                                elevation: 0,
                                child: IconButton(
                                  tooltip: tr(
                                    'Go to latest message',
                                    'Pumunta sa pinakabagong mensahe',
                                  ),
                                  onPressed: _jumpLatest,
                                  icon: Icon(
                                    Icons.arrow_downward_rounded,
                                    color: context.palette.red,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (_busy && _partial.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 6),
                      child: ThinkingDots(),
                    ),
                  _composer(context),
                ],
              ),
            ),
            if (_showHearts)
              Positioned.fill(child: FloatingHearts(key: ValueKey(_heartRun))),
          ],
        ),
      ),
    ),
  );
}

class _SwipeReply extends StatefulWidget {
  final Widget child;
  final VoidCallback onReply;
  final bool fromUser;
  const _SwipeReply({
    required this.child,
    required this.onReply,
    required this.fromUser,
  });
  @override
  State<_SwipeReply> createState() => _SwipeReplyState();
}

class _SwipeReplyState extends State<_SwipeReply> {
  static const double _maxOffset = 72.0;
  static const double _requiredDrag = 116.0;
  double _offset = 0;
  double _drag = 0;
  void _reset() => setState(() {
    _offset = 0;
    _drag = 0;
  });
  void _finish() {
    final ready = _drag >= _requiredDrag;
    _reset();
    if (ready) widget.onReply();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onHorizontalDragStart: (_) => _reset(),
    onHorizontalDragUpdate: (details) => setState(() {
      _drag = (_drag + details.delta.dx * (widget.fromUser ? -1 : 1))
          .clamp(0.0, _requiredDrag)
          .toDouble();
      _offset = _drag / _requiredDrag * _maxOffset;
    }),
    onHorizontalDragEnd: (_) => _finish(),
    onHorizontalDragCancel: _reset,
    child: Stack(
      alignment: widget.fromUser ? Alignment.centerRight : Alignment.centerLeft,
      children: [
        if (_offset > 8)
          Icon(
            Icons.reply_rounded,
            color: context.palette.red.withValues(
              alpha: _drag >= _requiredDrag ? 1 : .35,
            ),
          ),
        Transform.translate(
          offset: Offset(widget.fromUser ? -_offset : _offset, 0),
          child: widget.child,
        ),
      ],
    ),
  );
}

class _AnswerText extends StatelessWidget {
  final String text;
  const _AnswerText({required this.text});
  @override
  Widget build(BuildContext context) {
    final base = TextStyle(
      inherit: false,
      fontSize: context.u(14.5),
      fontWeight: FontWeight.w400,
      color: context.palette.text,
      height: 1.55,
      fontFamily: 'Roboto',
    );
    final lines = text.split('\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final line in lines)
          if (line.trim().isEmpty)
            const SizedBox(height: 10)
          else
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: _line(line, base),
            ),
      ],
    );
  }

  Widget _line(String line, TextStyle base) {
    final marker = RegExp(r'^(•|\d+\.)\s+').firstMatch(line);
    final content = marker == null ? line : line.substring(marker.end);
    final colon = content.indexOf(':');
    final heading =
        content.startsWith('Related AidWise guide:') ||
        content.startsWith('Kaugnay na guide sa AidWise:') ||
        (marker == null && content.endsWith(':'));
    final boldPrefix = marker != null && colon > 0 && colon < 70;
    final body = Text.rich(
      TextSpan(
        style: base,
        children: [
          if (heading)
            TextSpan(
              text: content,
              style: const TextStyle(fontWeight: FontWeight.w700),
            )
          else if (boldPrefix) ...[
            TextSpan(
              text: content.substring(0, colon + 1),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            TextSpan(text: content.substring(colon + 1)),
          ] else
            TextSpan(text: content),
        ],
      ),
    );
    if (marker == null) return body;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 26, child: Text(marker.group(1)!, style: base)),
        Expanded(child: body),
      ],
    );
  }
}
