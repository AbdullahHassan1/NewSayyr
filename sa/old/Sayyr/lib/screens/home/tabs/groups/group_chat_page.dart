import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:sayyr/models/plan.dart';
import 'package:sayyr/screens/home/tabs/plans/plan_details.dart';
import 'package:sayyr/services/plans_service.dart';

class GroupChatPage extends StatefulWidget {
  final String groupId;
  final String groupName;
  final bool isArabic;
  final String groupSubtitle;
  final String groupAvatarLabel;
  final Color groupColor;

  const GroupChatPage({
    super.key,
    required this.groupId,
    required this.groupName,
    this.isArabic = false,
    this.groupSubtitle = '',
    this.groupAvatarLabel = '',
    this.groupColor = const Color(0xFF1E7A4B),
  });

  @override
  State<GroupChatPage> createState() => _GroupChatPageState();
}

class ChatMessage {
  final String sender;
  final String text;
  final DateTime time;
  final bool isMine;
  final String type; // 'text' or 'plan'
  final Plan? plan;
  final Map<String, dynamic>? planMeta;
  final String? initials;

  ChatMessage({required this.sender, required this.text, DateTime? time, this.isMine = false, this.type = 'text', this.plan, this.planMeta, this.initials})
      : time = time ?? DateTime.now();
}

class _GroupChatPageState extends State<GroupChatPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  late List<ChatMessage> _messages;

  String get _groupInitials {
    final label = widget.groupAvatarLabel.trim();
    if (label.isNotEmpty) return label;
    final parts = widget.groupName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'G';
    if (parts.length == 1) return parts.first.characters.take(2).toString().toUpperCase();
    return (parts.first.characters.take(1).toString() + parts.last.characters.take(1).toString()).toUpperCase();
  }

  @override
  void initState() {
    super.initState();

    // Dummy conversation between Abdullah, Mishari, Faisal
    _messages = [
      ChatMessage(sender: 'Abdullah', text: widget.isArabic ? 'مرحبا شباب 👋' : 'Hey folks 👋', time: DateTime.now().subtract(const Duration(minutes: 40)), initials: 'A'),
      ChatMessage(sender: 'Mishari', text: widget.isArabic ? 'جاهزين للويكند؟' : 'Ready for the weekend?', time: DateTime.now().subtract(const Duration(minutes: 35)), initials: 'M'),
      ChatMessage(sender: 'Faisal', text: widget.isArabic ? 'نعم، متحمس' : 'Yes, excited', time: DateTime.now().subtract(const Duration(minutes: 30)), initials: 'F'),
    ];

    // If this is the AquaArabia Trip group, include a shared plan example
    if (widget.groupId == 'g3') {
      final samplePlan = Plan(
        name: widget.isArabic ? 'خطة يوم في القدية' : 'Qiddiya Day Plan',
        destinations: [
          {'name': 'Six Flags', 'image': 'assets/SixFlags.jpg'},
          {'name': 'Speed Park', 'image': 'assets/Speed_Park.jpg'},
        ],
      );

      _messages.add(ChatMessage(sender: 'Mishari', text: widget.isArabic ? 'أرسلت خطة' : 'Shared a plan', type: 'plan', plan: samplePlan, planMeta: {'transportation': 'Bus'}, initials: 'M'));
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendText() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(ChatMessage(sender: widget.isArabic ? 'أنت' : 'You', text: text, isMine: true, initials: 'Y'));
      _controller.clear();
    });
    Future.delayed(const Duration(milliseconds: 100), () {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 80,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _sharePlan() async {
    final plans = await PlansService.getPlans();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
            child: Container(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.isArabic ? 'مشاركة خطة' : 'Share Plan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  if (plans.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(widget.isArabic ? 'لا توجد خطط محفوظة' : 'No saved plans'),
                    )
                  else
                    ...plans.map((plan) => ListTile(
                          title: Text(plan.name),
                          subtitle: Text(plan.destinations.map((d) => d['name'] ?? d['title'] ?? '').join(', ')),
                          onTap: () {
                            Navigator.of(context).pop();
                            setState(() {
                              _messages.add(ChatMessage(sender: widget.isArabic ? 'أنت' : 'You', text: widget.isArabic ? 'مشاركة خطة' : 'Shared a plan', isMine: true, type: 'plan', plan: plan, initials: 'Y'));
                            });
                          },
                        ))
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPlanCard(ChatMessage msg) {
    final plan = msg.plan!;
    final firstDestination = plan.destinations.isNotEmpty ? plan.destinations.first : const <String, dynamic>{};
    final secondDestination = plan.destinations.length > 1 ? plan.destinations[1] : const <String, dynamic>{};

    return Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.76,
      ),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Theme.of(context).dividerColor.withOpacity(0.22)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.map_rounded, color: Theme.of(context).colorScheme.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(
                      plan.name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.isArabic ? 'خطة مشتركة' : 'Shared Plan',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildCompactRoutePreview(
            firstDestination: firstDestination,
            secondDestination: secondDestination,
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => PlanDetailsPage(plan: plan),
                  ),
                );
              },
              icon: const Icon(Icons.visibility_rounded, size: 17),
              label: Text(widget.isArabic ? 'عرض الخطة' : 'View Plan'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.primary,
                side: BorderSide(color: Theme.of(context).colorScheme.primary.withOpacity(0.30)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
                padding: const EdgeInsets.symmetric(vertical: 9),
                minimumSize: const Size(0, 38),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactRoutePreview({
    required Map<String, dynamic> firstDestination,
    required Map<String, dynamic> secondDestination,
  }) {
    final firstName = (firstDestination['name'] ?? firstDestination['title'] ?? 'Six Flags').toString();
    final secondName = (secondDestination['name'] ?? secondDestination['title'] ?? 'Speed Park').toString();
    final firstImage = _destinationImageFor(firstDestination);
    final secondImage = _destinationImageFor(secondDestination);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor.withOpacity(0.18)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildMiniDestinationCard(
            imagePath: firstImage,
            title: firstName,
            caption: widget.isArabic ? 'الوجهة الأولى' : 'First stop',
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 20,
            child: Column(
              children: [
                Expanded(
                  child: Container(width: 2, color: Theme.of(context).dividerColor.withOpacity(0.18)),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Icon(Icons.keyboard_double_arrow_down_rounded, size: 16, color: Theme.of(context).colorScheme.primary),
                ),
                Expanded(
                  child: Container(width: 2, color: Theme.of(context).dividerColor.withOpacity(0.18)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _buildMiniDestinationCard(
            imagePath: secondImage,
            title: secondName,
            caption: widget.isArabic ? 'الوجهة الثانية' : 'Next stop',
          ),
        ],
      ),
    );
  }

  Widget _buildMiniDestinationCard({
    required String imagePath,
    required String title,
    required String caption,
  }) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor.withOpacity(0.18)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              imagePath,
              width: 46,
              height: 46,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 46,
                height: 46,
                color: Theme.of(context).colorScheme.primary.withOpacity(0.08),
                child: Icon(Icons.image_rounded, color: Theme.of(context).colorScheme.primary),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  caption,
                  style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: Theme.of(context).hintColor),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Theme.of(context).textTheme.bodyMedium?.color),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.route_rounded, size: 16, color: Theme.of(context).hintColor),
        ],
      ),
    );
  }

  String _destinationImageFor(Map<String, dynamic> destination) {
    final explicit = destination['image']?.toString();
    if (explicit != null && explicit.isNotEmpty) return explicit;

    final name = (destination['name'] ?? destination['title'] ?? '').toString().toLowerCase();
    if (name.contains('speed park')) return 'assets/Speed_Park.jpg';
    if (name.contains('six flags')) return 'assets/SixFlags.jpg';
    if (name.contains('aqua')) return 'assets/AquaArabia.jpg';
    if (name.contains('stadium')) return 'assets/MBS_Stadium.jpg';
    return 'assets/SixFlags.jpg';
  }

  Widget _buildAvatar(String initials, {Color? backgroundColor, Color? foregroundColor}) {
    return CircleAvatar(
      radius: 16,
      backgroundColor: backgroundColor ?? Theme.of(context).colorScheme.primary.withOpacity(0.14),
      foregroundColor: foregroundColor ?? Theme.of(context).colorScheme.primary,
      child: Text(
        initials,
        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
      ),
    );
  }

  Widget _buildBackButton() {
    return IconButton(
      icon: Container(
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(
          color: Color.fromRGBO(0, 0, 0, 0.3),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.1),
              blurRadius: 10,
              spreadRadius: 1,
            ),
          ],
        ),
        child: const Icon(
          Icons.arrow_back_ios_new_rounded,
          color: Colors.white,
          size: 20,
        ),
      ),
      onPressed: () => Navigator.of(context).pop(),
    );
  }

  Widget _buildMessageBubble(ChatMessage m) {
    final isMine = m.isMine;
    final bubbleColor = isMine ? Theme.of(context).colorScheme.primary : const Color(0xFFF4F5F7);
    final textColor = isMine ? Colors.white : Theme.of(context).textTheme.bodyLarge?.color;

    return Row(
      mainAxisAlignment: isMine ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (!isMine) ...[
          _buildAvatar(m.initials ?? m.sender.characters.take(1).toString().toUpperCase()),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Container(
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.74),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: bubbleColor,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(18),
                topRight: const Radius.circular(18),
                bottomLeft: Radius.circular(isMine ? 18 : 6),
                bottomRight: Radius.circular(isMine ? 6 : 18),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (m.type == 'plan' && m.plan != null)
                  _buildPlanCard(m)
                else
                  Text(
                    m.text,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 15,
                      height: 1.3,
                    ),
                  ),
                const SizedBox(height: 6),
                Align(
                  alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
                  child: Text(
                    TimeOfDay.fromDateTime(m.time).format(context),
                    style: TextStyle(
                      fontSize: 11,
                      color: isMine ? Colors.white.withOpacity(0.75) : Theme.of(context).hintColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (isMine) ...[
          const SizedBox(width: 8),
          _buildAvatar(m.initials ?? 'Y', backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.15)),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: widget.isArabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 1,
          shadowColor: Colors.black.withOpacity(0.12),
          toolbarHeight: 74,
          leading: _buildBackButton(),
          titleSpacing: 0,
          title: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: widget.groupColor.withOpacity(0.18),
                child: Text(
                  _groupInitials,
                  style: TextStyle(
                    color: widget.groupColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.groupName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, height: 1.1),
                    ),
                    if (widget.groupSubtitle.isNotEmpty)
                      Text(
                        widget.groupSubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor, height: 1.1),
                      ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.ios_share_rounded),
              tooltip: widget.isArabic ? 'مشاركة خطة' : 'Share Plan',
              onPressed: _sharePlan,
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: ListView.separated(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                  itemCount: _messages.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) => _buildMessageBubble(_messages[index]),
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 12,
                      offset: const Offset(0, -2),
                    ),
                  ],
                  border: Border(
                    top: BorderSide(color: Theme.of(context).dividerColor.withOpacity(0.25)),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.add_circle_outline_rounded),
                        color: Theme.of(context).colorScheme.primary,
                        tooltip: widget.isArabic ? 'مشاركة خطة' : 'Share Plan',
                        onPressed: _sharePlan,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7F7F7),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: Theme.of(context).dividerColor.withOpacity(0.25)),
                        ),
                        child: TextField(
                          controller: _controller,
                          minLines: 1,
                          maxLines: 4,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _sendText(),
                          decoration: InputDecoration(
                            hintText: widget.isArabic ? 'اكتب رسالة' : 'Type a message',
                            hintStyle: TextStyle(color: Theme.of(context).hintColor),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Material(
                      color: Theme.of(context).colorScheme.primary,
                      shape: const CircleBorder(),
                      elevation: 2,
                      shadowColor: Colors.black26,
                      child: IconButton(
                        onPressed: _sendText,
                        icon: const Icon(Icons.send_rounded),
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
