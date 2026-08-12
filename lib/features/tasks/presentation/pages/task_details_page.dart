import 'dart:async';

import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/tasks/domain/entities/board_task.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/task_board_card.dart';
import 'package:intl/intl.dart';

class TaskDetailsPage extends StatefulWidget {
  const TaskDetailsPage({
    super.key,
    required this.taskId,
    this.task,
  });

  final String taskId;
  final BoardTask? task;

  @override
  State<TaskDetailsPage> createState() => _TaskDetailsPageState();
}

class _TaskDetailsPageState extends State<TaskDetailsPage> {
  static const _primary = Color(0xFF4648D4);
  static const _secondary = Color(0xFFB4136D);
  static const _tertiary = Color(0xFF4F5D70);
  static const _tertiaryContainer = Color(0xFF677689);
  static const _bg = Color(0xFFF7F9FB);

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _estimateCtrl;
  late final TextEditingController _commentCtrl;

  late String _status;
  String? _priority;
  late DateTime _startDate;
  late DateTime _dueDate;
  int _tab = 1; // Attachments active per mock
  bool _tracking = false;
  Duration _elapsed = const Duration(hours: 0, minutes: 42, seconds: 15);
  Timer? _timer;

  static final _dtFmt = DateFormat('MM/dd/yyyy hh:mm a');

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    _titleCtrl = TextEditingController(
      text: t?.title == null || t!.title.startsWith('Task ')
          ? 'UI Implementation'
          : t.title,
    );
    _descCtrl = TextEditingController(text: t?.description ?? '');
    _estimateCtrl = TextEditingController();
    _commentCtrl = TextEditingController();
    _status = switch (t?.status) {
      TaskBoardStatus.todo => 'TODO',
      TaskBoardStatus.pending => 'PENDING',
      TaskBoardStatus.complete => 'DONE',
      _ => 'IN PROGRESS',
    };
    _priority = t?.priority == 'Urgent' ? 'High' : t?.priority;
    _startDate = DateTime(2026, 6, 9);
    _dueDate = DateTime(2026, 6, 10);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _estimateCtrl.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  String get _timerLabel {
    final h = _elapsed.inHours.toString().padLeft(2, '0');
    final m = (_elapsed.inMinutes % 60).toString().padLeft(2, '0');
    final s = (_elapsed.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  void _toggleTimer() {
    if (_tracking) {
      _timer?.cancel();
      setState(() => _tracking = false);
      return;
    }
    setState(() => _tracking = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _elapsed += const Duration(seconds: 1));
    });
  }

  Future<void> _pickDate({required bool start}) async {
    final initial = start ? _startDate : _dueDate;
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;
    final next = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    setState(() {
      if (start) {
        _startDate = next;
      } else {
        _dueDate = next;
      }
    });
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Changes saved'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.of(context).pop(true);
  }

  InputDecoration _fieldDeco({
    String? hint,
    Widget? suffix,
    bool errorStyle = false,
  }) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      suffixIcon: suffix,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: errorStyle
              ? AppColors.danger.withValues(alpha: 0.3)
              : const Color(0xFFC7C4D7),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: errorStyle
              ? AppColors.danger.withValues(alpha: 0.3)
              : const Color(0xFFC7C4D7),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: errorStyle ? AppColors.danger : _primary,
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final subCount = widget.task?.subtasks.length ?? 3;

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded, color: _primary),
        ),
        title: const Text(
          'Task Details',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: _primary,
          ),
        ),
        titleSpacing: 0,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded, color: Color(0xFF464554)),
            onSelected: (v) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(v),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'Duplicate', child: Text('Duplicate')),
              PopupMenuItem(value: 'Archive', child: Text('Archive')),
              PopupMenuItem(value: 'Delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Text(
                    'test sub 1',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.05,
                      color: Colors.black.withValues(alpha: 0.45),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: Colors.black.withValues(alpha: 0.35),
                  ),
                  Text(
                    widget.task?.title ?? 'task s 1',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.05,
                      color: Colors.black.withValues(alpha: 0.45),
                    ),
                  ),
                ],
              ),
            ),
            _Label('Title'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _titleCtrl,
              style: const TextStyle(fontSize: 16),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
              decoration: _fieldDeco(),
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Label('Task Status'),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: _status,
                        decoration: _fieldDeco(),
                        items: const [
                          DropdownMenuItem(value: 'TODO', child: Text('TODO')),
                          DropdownMenuItem(
                            value: 'IN PROGRESS',
                            child: Text('IN PROGRESS'),
                          ),
                          DropdownMenuItem(
                            value: 'PENDING',
                            child: Text('PENDING'),
                          ),
                          DropdownMenuItem(value: 'DONE', child: Text('DONE')),
                        ],
                        onChanged: (v) =>
                            setState(() => _status = v ?? _status),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Label('Task Priority'),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: _priority,
                        hint: const Text('Choose Task Priority'),
                        decoration: _fieldDeco(),
                        items: const [
                          DropdownMenuItem(value: 'Low', child: Text('Low')),
                          DropdownMenuItem(
                            value: 'Medium',
                            child: Text('Medium'),
                          ),
                          DropdownMenuItem(value: 'High', child: Text('High')),
                        ],
                        onChanged: (v) => setState(() => _priority = v),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Label('Start Date'),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: () => _pickDate(start: true),
                        borderRadius: BorderRadius.circular(8),
                        child: InputDecorator(
                          decoration: _fieldDeco(
                            suffix: const Icon(
                              Icons.calendar_today_rounded,
                              size: 20,
                            ),
                          ),
                          child: Text(
                            _dtFmt.format(_startDate),
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Label('Due Date'),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: () => _pickDate(start: false),
                        borderRadius: BorderRadius.circular(8),
                        child: InputDecorator(
                          decoration: _fieldDeco(
                            errorStyle: true,
                            suffix: const Icon(
                              Icons.event_busy_rounded,
                              size: 20,
                              color: AppColors.danger,
                            ),
                          ),
                          child: Text(
                            _dtFmt.format(_dueDate),
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.danger,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Label('Track Time'),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2F4F6),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFC7C4D7)),
                        ),
                        child: Row(
                          children: [
                            const SizedBox(width: 8),
                            const Icon(Icons.timer_outlined, size: 20),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                _timerLabel,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            FilledButton(
                              onPressed: _toggleTimer,
                              style: FilledButton.styleFrom(
                                backgroundColor: _primary,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(_tracking ? 'Stop' : 'Start'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Label('Time Estimate'),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _estimateCtrl,
                        decoration: _fieldDeco(
                          hint: 'Empty',
                          suffix: IconButton(
                            onPressed: () => _estimateCtrl.clear(),
                            icon: const Icon(Icons.close_rounded, size: 18),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _Label('Assigned To'),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFC7C4D7)),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 72,
                    height: 32,
                    child: Stack(
                      children: [
                        _AssigneeChip(
                          'AR',
                          const Color(0xFF6063EE),
                          Colors.white,
                        ),
                        Positioned(
                          left: 20,
                          child: _AssigneeChip(
                            'ML',
                            const Color(0xFFFD56A7),
                            const Color(0xFF600037),
                          ),
                        ),
                        Positioned(
                          left: 40,
                          child: _AssigneeChip(
                            '+',
                            _tertiaryContainer,
                            Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      '2 Users assigned',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF464554),
                      ),
                    ),
                  ),
                  const Icon(Icons.expand_more_rounded, color: Color(0xFF464554)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _Label('Description'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _descCtrl,
              maxLines: 4,
              decoration: _fieldDeco(hint: 'Add a description...'),
            ),
            const SizedBox(height: 20),
            Divider(color: Colors.black.withValues(alpha: 0.08)),
            Row(
              children: [
                _DetailTab(
                  label: 'Subtasks',
                  badge: '$subCount',
                  selected: _tab == 0,
                  onTap: () => setState(() => _tab = 0),
                ),
                const SizedBox(width: 20),
                _DetailTab(
                  label: 'Attachments',
                  selected: _tab == 1,
                  onTap: () => setState(() => _tab = 1),
                ),
              ],
            ),
            Divider(height: 1, color: Colors.black.withValues(alpha: 0.08)),
            const SizedBox(height: 14),
            if (_tab == 0)
              ..._buildSubtasks()
            else ...[
              _Label('Image'),
              const SizedBox(height: 6),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _primary.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Material(
                      color: const Color(0xFFF2F4F6),
                      child: InkWell(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('File picker'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            border: Border(
                              right: BorderSide(
                                color: _primary.withValues(alpha: 0.3),
                              ),
                            ),
                          ),
                          child: const Text(
                            'Choose File',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF464554),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 14),
                        child: Text(
                          'No file chosen',
                          style: TextStyle(
                            fontSize: 14,
                            fontStyle: FontStyle.italic,
                            color: Color(0xFF464554),
                          ),
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(right: 12),
                      child: Icon(Icons.check_circle_rounded, color: _primary),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    color: _tertiary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    child: const Text(
                      'ACTIVITY LOGS',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _LogRow(
                          letter: 'A',
                          bg: const Color(0xFF6063EE),
                          fg: Colors.white,
                          rich: const TextSpan(
                            children: [
                              TextSpan(
                                text: 'You',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                              TextSpan(text: ' created this task'),
                            ],
                          ),
                          time: '2026-06-08 • 09:45 AM',
                        ),
                        const SizedBox(height: 12),
                        _LogRow(
                          letter: 'M',
                          bg: const Color(0xFFFD56A7),
                          fg: const Color(0xFF600037),
                          rich: TextSpan(
                            children: [
                              const TextSpan(
                                text: 'M. Lopez',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                              const TextSpan(text: ' updated status to '),
                              TextSpan(
                                text: 'In Progress',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: _secondary,
                                ),
                              ),
                            ],
                          ),
                          time: 'Today • 10:20 AM',
                        ),
                        const SizedBox(height: 16),
                        _Label('Add Comment'),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _commentCtrl,
                          maxLines: 2,
                          decoration: _fieldDeco(),
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton.icon(
                            onPressed: () {
                              if (_commentCtrl.text.trim().isEmpty) return;
                              _commentCtrl.clear();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Comment submitted'),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: _secondary,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                            ),
                            icon: const Icon(Icons.send_rounded, size: 18),
                            label: const Text(
                              'Submit',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Material(
        color: Colors.white,
        elevation: 12,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: FilledButton.styleFrom(
                      backgroundColor: _tertiaryContainer,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Close',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: _save,
                    style: FilledButton.styleFrom(
                      backgroundColor: _primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Save Changes',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildSubtasks() {
    final list = widget.task?.subtasks;
    if (list == null || list.isEmpty) {
      return [
        Text(
          'No subtasks',
          style: TextStyle(color: Colors.black.withValues(alpha: 0.45)),
        ),
      ];
    }
    return [
      for (var i = 0; i < list.length; i++) ...[
        if (i > 0) const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF2F4F6),
            borderRadius: BorderRadius.circular(10),
            border: Border(
              left: BorderSide(
                color: TaskBoardCard.statusColor(list[i].status),
                width: 3,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                list[i].title,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 2),
              Text(
                list[i].description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF464554),
                ),
              ),
            ],
          ),
        ),
      ],
    ];
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.05,
        color: Color(0xFF464554),
      ),
    );
  }
}

class _DetailTab extends StatelessWidget {
  const _DetailTab({
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? const Color(0xFF4648D4) : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                letterSpacing: 0.05,
                color: selected
                    ? const Color(0xFF4648D4)
                    : const Color(0xFF464554),
              ),
            ),
            if (badge != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFE6E8EA),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  badge!,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AssigneeChip extends StatelessWidget {
  const _AssigneeChip(this.label, this.bg, this.fg);

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: fg,
        ),
      ),
    );
  }
}

class _LogRow extends StatelessWidget {
  const _LogRow({
    required this.letter,
    required this.bg,
    required this.fg,
    required this.rich,
    required this.time,
  });

  final String letter;
  final Color bg;
  final Color fg;
  final TextSpan rich;
  final String time;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4F6),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Text(
              letter,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: fg,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  rich,
                  style: const TextStyle(fontSize: 14, color: Color(0xFF191C1E)),
                ),
                const SizedBox(height: 2),
                Text(
                  time,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF464554),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
