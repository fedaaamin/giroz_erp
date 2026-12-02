import 'package:uuid/uuid.dart';
import 'package:giroz_erp/features/tracker/data/task_templates.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_customers_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/customer/new_customer_section_title.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_nested_scaffold.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_session_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_primary_button.dart';

class NewCustomerForm extends StatefulWidget {
  const NewCustomerForm({super.key});

  @override
  State<NewCustomerForm> createState() => _NewCustomerFormState();
}

class _NewCustomerFormState extends State<NewCustomerForm> {
  final _name = TextEditingController();

  final _contact = TextEditingController();
  final _phone = TextEditingController();
  final _altPhone = TextEditingController();
  final _address = TextEditingController();
  final _landmark = TextEditingController();
  final _trn = TextEditingController();
  final _credit = TextEditingController(text: '3000');
  final _notes = TextEditingController();
  final _areaCtrl = TextEditingController();
  final _customTask = TextEditingController();

  String _channel = 'تجزئة';
  String? _areaId;
  String _areaName = '';
  String _areaNameEn = '';
  double? _lat;
  double? _lng;
  bool _busy = false;
  bool _locBusy = false;
  final _tasks = <TaskChecklistItem>[];

  @override
  void dispose() {
    _name.dispose();
    _contact.dispose();
    _phone.dispose();
    _altPhone.dispose();
    _address.dispose();
    _landmark.dispose();
    _trn.dispose();
    _credit.dispose();
    _notes.dispose();
    _areaCtrl.dispose();
    _customTask.dispose();
    super.dispose();
  }

  List<({String id, String name, String nameEn})> _areas(
    List<Customer> customers,
  ) {
    final map = <String, ({String id, String name, String nameEn})>{};
    for (final c in customers) {
      if (c.areaId.isEmpty) continue;
      map.putIfAbsent(
        c.areaId,
        () => (id: c.areaId, name: c.areaName, nameEn: c.areaNameEn),
      );
    }
    return map.values.toList()..sort((a, b) => a.name.compareTo(b.name));
  }

  Future<void> _pickArea(
    TrackerL10n l10n,
    bool isAr,
    List<({String id, String name, String nameEn})> areas,
  ) async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (areas.isEmpty) {
      context.showError(l10n.mustPickArea);
      return;
    }
    final maxH = MediaQuery.sizeOf(context).height * 0.45;
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      constraints: BoxConstraints(maxHeight: maxH),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Text(
                l10n.areaRequired,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: areas.length,
                itemBuilder: (_, i) {
                  final a = areas[i];
                  return ListTile(
                    dense: true,
                    title: Text(
                      isAr ? a.name : a.nameEn,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    trailing: _areaId == a.id
                        ? Icon(Icons.check, color: TrackerColors.primary)
                        : null,
                    onTap: () => Navigator.pop(ctx, a.id),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
    if (picked == null || !mounted) return;
    final selected = areas.where((a) => a.id == picked).firstOrNull;
    setState(() {
      _areaId = picked;
      _areaName = selected?.name ?? '';
      _areaNameEn = selected?.nameEn ?? '';
      _areaCtrl.text = selected == null
          ? ''
          : (isAr ? selected.name : selected.nameEn);
    });
  }

  Future<void> _captureGps(TrackerL10n l10n) async {
    setState(() => _locBusy = true);
    final gps = await context.read<TrackerSessionCubit>().currentGps();
    if (!mounted) return;
    setState(() {
      _lat = gps.lat;
      _lng = gps.lng;
      _locBusy = false;
    });
    context.showOk(l10n.locationCaptured);
  }

  void _toggleTemplate(TaskTemplateItem t, bool isAr) {
    final exists = _tasks.any((x) => x.id == t.id);
    setState(() {
      if (exists) {
        _tasks.removeWhere((x) => x.id == t.id);
      } else {
        _tasks.add(
          TaskChecklistItem(
            id: t.id,
            title: t.title(isAr),
            detail: t.detail(isAr),
            kind: t.kind,
          ),
        );
      }
    });
  }

  void _addCustomTask(TrackerL10n l10n) {
    final title = _customTask.text.trim();
    if (title.isEmpty) {
      context.showError(l10n.customTaskTitle);
      return;
    }
    setState(() {
      _tasks.add(
        TaskChecklistItem(
          id: 'custom-${const Uuid().v4().substring(0, 8)}',
          title: title,
          kind: VisitTaskKind.check,
        ),
      );
      _customTask.clear();
    });
  }

  Future<void> _submit(TrackerL10n l10n) async {
    if (_name.text.trim().isEmpty ||
        _phone.text.trim().isEmpty ||
        _address.text.trim().isEmpty) {
      context.showError(l10n.mustEnterNamePhoneAddress);
      return;
    }
    if (_areaId == null) {
      context.showError(l10n.mustPickArea);
      return;
    }
    setState(() => _busy = true);
    final cubit = context.read<TrackerSessionCubit>();
    var latitude = _lat;
    var longitude = _lng;
    if (latitude == null || longitude == null) {
      final gps = await cubit.currentGps();
      latitude = gps.lat;
      longitude = gps.lng;
    }
    final request = await cubit.registerCustomer(
      name: _name.text.trim(),
      contactName: _contact.text.trim(),
      phone: _phone.text.trim(),
      altPhone: _altPhone.text.trim(),
      address: _address.text.trim(),
      landmark: _landmark.text.trim(),
      lat: latitude,
      lng: longitude,
      channel: _channel,
      areaId: _areaId!,
      areaName: _areaName,
      areaNameEn: _areaNameEn,
      trn: _trn.text.trim(),
      notes: _notes.text.trim(),
      requestedCreditLimit: double.tryParse(
        _credit.text.trim().replaceAll(',', ''),
      ),
      suggestedTasks: List.unmodifiable(_tasks),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (request == null) return;
    context.showOk(l10n.requestSent);
    Navigator.pop(context);
  }

  IconData _kindIcon(VisitTaskKind kind) => switch (kind) {
    VisitTaskKind.photo => Icons.photo_camera_outlined,
    VisitTaskKind.file => Icons.upload_file_outlined,
    VisitTaskKind.shelf => Icons.inventory_2_outlined,
    VisitTaskKind.check => Icons.task_alt_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final isAr = l10n.isAr;
    final customers = context.watch<TrackerCustomersCubit>().state.customers;
    final areas = _areas(customers);

    return TrackerNestedScaffold(
      title: l10n.registerNewCustomer,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          TrackerCard(
            color: TrackerColors.infoSoft,
            child: Text(
              l10n.newCustomerHint,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: TrackerColors.text,
              ),
            ),
          ),
          NewCustomerSectionTitle(l10n.basicDetails),
          TextField(
            controller: _name,
            decoration: InputDecoration(labelText: l10n.outletName),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _contact,
            decoration: InputDecoration(labelText: l10n.contactPerson),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(labelText: '${l10n.phone} *'),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _altPhone,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(labelText: l10n.altPhone),
            textInputAction: TextInputAction.next,
          ),
          NewCustomerSectionTitle(l10n.locationDetails),
          TextField(
            readOnly: true,
            controller: _areaCtrl,
            style: TextStyle(fontSize: 16, color: TrackerColors.text),
            decoration: InputDecoration(
              labelText: l10n.areaRequired,
              hintText: l10n.mustPickArea,
              suffixIcon: IconButton(
                icon: const Icon(Icons.arrow_drop_down),
                onPressed: () => _pickArea(l10n, isAr, areas),
              ),
            ),
            onTap: () => _pickArea(l10n, isAr, areas),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _address,
            minLines: 2,
            maxLines: 3,
            decoration: InputDecoration(labelText: '${l10n.addressLabel} *'),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _landmark,
            decoration: InputDecoration(labelText: l10n.landmark),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          TrackerCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.my_location, color: TrackerColors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _lat == null
                            ? l10n.captureLocation
                            : '${l10n.locationCaptured}\n${_lat!.toStringAsFixed(5)}, ${_lng!.toStringAsFixed(5)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: TrackerColors.text,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _locBusy ? null : () => _captureGps(l10n),
                  icon: _locBusy
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.gps_fixed),
                  label: Text(l10n.captureLocation),
                ),
              ],
            ),
          ),
          NewCustomerSectionTitle(l10n.commercialDetails),
          DropdownMenu<String>(
            initialSelection: _channel,
            label: Text(l10n.channel),
            expandedInsets: EdgeInsets.zero,
            onSelected: (v) => setState(() => _channel = v ?? _channel),
            dropdownMenuEntries: [
              DropdownMenuEntry(value: 'تجزئة', label: l10n.channelRetail),
              DropdownMenuEntry(value: 'كشك', label: l10n.channelKiosk),
              DropdownMenuEntry(value: 'جملة', label: l10n.channelWholesale),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _trn,
            decoration: InputDecoration(labelText: l10n.trn),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _credit,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: l10n.requestedCredit),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notes,
            minLines: 3,
            maxLines: 5,
            decoration: InputDecoration(labelText: l10n.customerNotes),
          ),
          NewCustomerSectionTitle(l10n.customerVisitTasks),
          Text(
            l10n.customerVisitTasksHint,
            style: TextStyle(fontSize: 12, color: TrackerColors.textMuted),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in TaskTemplates.sales)
                FilterChip(
                  selected: _tasks.any((x) => x.id == t.id),
                  avatar: Icon(_kindIcon(t.kind), size: 16),
                  label: Text(
                    t.title(isAr),
                    style: const TextStyle(fontSize: 12),
                  ),
                  onSelected: (_) => _toggleTemplate(t, isAr),
                  selectedColor: TrackerColors.primarySoft,
                  checkmarkColor: TrackerColors.primary,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: _customTask,
                  decoration: InputDecoration(
                    labelText: l10n.addCustomTask,
                    hintText: l10n.customTaskTitle,
                  ),
                  onSubmitted: (_) => _addCustomTask(l10n),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: () => _addCustomTask(l10n),
                icon: const Icon(Icons.add),
                style: IconButton.styleFrom(
                  backgroundColor: TrackerColors.fill,
                ),
              ),
            ],
          ),
          if (_tasks.isNotEmpty) ...[
            const SizedBox(height: 12),
            for (var i = 0; i < _tasks.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TrackerCard(
                  child: Row(
                    children: [
                      Icon(
                        _kindIcon(_tasks[i].kind),
                        color: TrackerColors.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _tasks[i].title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (_tasks[i].detail.isNotEmpty)
                              Text(
                                _tasks[i].detail,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: TrackerColors.textMuted,
                                ),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => setState(() => _tasks.removeAt(i)),
                        icon: const Icon(
                          Icons.delete_outline,
                          color: TrackerColors.danger,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
          const SizedBox(height: 24),
          TrackerPrimaryButton(
            label: l10n.sendToSupervisor,
            loading: _busy,
            icon: Icons.send,
            onPressed: () => _submit(l10n),
          ),
        ],
      ),
    );
  }
}
