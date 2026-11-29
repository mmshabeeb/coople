import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/error_formatter.dart';
import '../../../core/theme/coople_theme.dart';
import '../../../core/widgets/coople_widgets.dart';
import '../../safety/data/safety_repository.dart';
import '../../safety/presentation/report_sheet.dart';
import '../data/post_repository.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, required this.matchId});

  final String matchId;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  ChatHeader? _header;
  List<ChatMessageItem> _messages = const [];
  RealtimeChannel? _channel;
  bool _loading = true;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _channel?.unsubscribe();
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final repo = ref.read(postRepositoryProvider);
      final results = await Future.wait([
        repo.loadChatHeader(widget.matchId),
        repo.loadMessages(widget.matchId),
      ]);
      _channel ??= repo.subscribeMessages(widget.matchId, _refreshMessages);
      if (!mounted) return;
      setState(() {
        _header = results[0] as ChatHeader;
        _messages = results[1] as List<ChatMessageItem>;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = formatAppError(e);
        _loading = false;
      });
    }
  }

  Future<void> _refreshMessages() async {
    try {
      final msgs =
          await ref.read(postRepositoryProvider).loadMessages(widget.matchId);
      if (!mounted) return;
      setState(() => _messages = msgs);
    } catch (_) {}
  }

  Future<void> _send() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref.read(postRepositoryProvider).sendMessage(widget.matchId, text);
      _msgCtrl.clear();
      await _refreshMessages();
    } catch (e) {
      setState(() => _error = formatAppError(e));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final myUid = ref.read(postRepositoryProvider).currentUserId;
    final h = _header;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 14, 12),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: CoopleColors.border)),
              ),
              child: Row(
                children: [
                  CoopleBackButton(
                    size: 44,
                    onPressed: () =>
                        context.canPop() ? context.pop() : context.go('/home'),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: Color(0xFF5B4478),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      (h?.otherFirstName.isNotEmpty ?? false)
                          ? h!.otherFirstName[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          h != null
                              ? '${h.otherFirstName}, ${h.otherAge}'
                              : 'Match chat',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (h != null)
                          Text(
                            'Met at ${h.vibe} · ${DateFormat('EEE').format(h.startsAt.toLocal())}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: CoopleColors.muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: CoopleColors.muted),
                    color: CoopleColors.surface,
                    onSelected: (action) async {
                      if (h == null) return;
                      if (action == 'report') {
                        await showReportUserSheet(
                          context,
                          ref,
                          reportedUserId: h.otherUserId,
                          displayName: h.otherFirstName,
                          meetupId: h.meetupId,
                        );
                      } else if (action == 'block') {
                        await ref
                            .read(safetyRepositoryProvider)
                            .blockUser(h.otherUserId);
                        if (context.mounted) context.go('/home');
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'report', child: Text('Report')),
                      PopupMenuItem(value: 'block', child: Text('Block user')),
                    ],
                  ),
                ],
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: CoopleErrorBanner(message: _error!),
              ),
            Expanded(
              child: _loading
                  ? const Center(
                      child:
                          CircularProgressIndicator(color: CoopleColors.pink),
                    )
                  : ListView(
                      controller: _scrollCtrl,
                      padding: const EdgeInsets.all(20),
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 18,
                          ),
                          decoration: BoxDecoration(
                            color: CoopleColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: CoopleColors.border),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _OverlapCircle(
                                    label: 'Y',
                                    color: const Color(0xFF7A4A5E),
                                  ),
                                  Transform.translate(
                                    offset: const Offset(-14, 0),
                                    child: _OverlapCircle(
                                      label: (h?.otherFirstName.isNotEmpty ??
                                              false)
                                          ? h!.otherFirstName[0].toUpperCase()
                                          : 'M',
                                      color: const Color(0xFF5B4478),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                "It's a Coople",
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  color: CoopleColors.pink,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'You both picked each other. Profiles and chat are now open.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: CoopleColors.subtext,
                                  height: 1.45,
                                ),
                              ),
                              if (h?.couponCode != null) ...[
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: CoopleColors.surfaceLow,
                                    borderRadius: BorderRadius.circular(12),
                                    border:
                                        Border.all(color: CoopleColors.peach),
                                  ),
                                  child: Text(
                                    'Coupon: ${h!.couponCode} · ${h.couponOffer ?? ''}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: CoopleColors.peach,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Center(
                          child: Text(
                            'Today',
                            style: TextStyle(
                              fontSize: 11,
                              color: CoopleColors.muted,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        for (final msg in _messages) ...[
                          Align(
                            alignment: msg.senderId == myUid
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth:
                                    MediaQuery.sizeOf(context).width * 0.76,
                              ),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: msg.senderId == myUid
                                      ? CoopleColors.pink
                                      : CoopleColors.surface,
                                  border: msg.senderId == myUid
                                      ? null
                                      : Border.all(color: CoopleColors.border),
                                  borderRadius: BorderRadius.only(
                                    topLeft: const Radius.circular(18),
                                    topRight: const Radius.circular(18),
                                    bottomLeft: Radius.circular(
                                      msg.senderId == myUid ? 18 : 6,
                                    ),
                                    bottomRight: Radius.circular(
                                      msg.senderId == myUid ? 6 : 18,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  msg.body,
                                  style: TextStyle(
                                    fontSize: 14,
                                    height: 1.45,
                                    color: msg.senderId == myUid
                                        ? CoopleColors.bg
                                        : CoopleColors.text,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 6),
                        InkWell(
                          onTap: () => context.push('/create/one'),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: CoopleColors.mutedDim),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 20,
                                  color: CoopleColors.peach,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Plan a 1+1 meetup with ${h?.otherFirstName ?? 'them'}',
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                                const Text(
                                  'Plan',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: CoopleColors.pink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
              decoration: const BoxDecoration(
                color: CoopleColors.surfaceLow,
                border: Border(top: BorderSide(color: CoopleColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('chat_input'),
                      controller: _msgCtrl,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText:
                            'Message ${h?.otherFirstName ?? 'your Coople'}',
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(999),
                          borderSide:
                              const BorderSide(color: CoopleColors.border),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  InkWell(
                    key: const Key('chat_send_btn'),
                    onTap: _send,
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: CoopleColors.pink,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.arrow_forward,
                        color: CoopleColors.bg,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OverlapCircle extends StatelessWidget {
  const _OverlapCircle({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: CoopleColors.bg, width: 3),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
      ),
    );
  }
}
