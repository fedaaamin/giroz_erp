import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/sales_claim_access.dart';
import 'package:giroz_erp/features/sales/data/models/create_customer/created_customer.dart';
import 'package:giroz_erp/features/sales/logic/cubit/customer_create_cubit.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/sales/data/models/create_customer/create_customer_draft.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/ui/widgets/customer/create_customer_dialog_body.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<CreatedCustomer?> showCreateCustomerDialog(BuildContext context) {
  final claims = context.read<ClaimsCubit>().state;
  if (!SalesClaimAccess.canCreateCustomer(claims)) {
    return Future<CreatedCustomer?>.value(null);
  }

  return showDialog<CreatedCustomer>(
    context: context,
    builder: (dialogContext) {
      return BlocProvider(
        create: (_) => sl<CustomerCreateCubit>()..loadLookups(),
        child: const CreateCustomerDialog(),
      );
    },
  );
}

class CreateCustomerDialog extends StatefulWidget {
  const CreateCustomerDialog({super.key});

  @override
  State<CreateCustomerDialog> createState() => _CreateCustomerDialogState();
}

class _CreateCustomerDialogState extends State<CreateCustomerDialog> {
  final _nameCtrl = TextEditingController();
  final _representativeCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  String? _paymentTermId;
  String? _paymentMethodId;
  String? _countryId;
  String? _governmentId;
  String? _nameError;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _representativeCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = l10n.crmFieldRequired);
      return;
    }
    setState(() {
      _nameError = null;
      _error = null;
      _saving = true;
    });
    try {
      final created = await context.read<CustomerCreateCubit>().create(
        _draft(name),
      );
      if (!mounted) return;
      Navigator.of(context).pop(_withPaymentTerm(created));
    } on ApiException catch (error) {
      _showError(error.message);
    } catch (_) {
      _showError(l10n.errorGeneric);
    }
  }

  CreatedCustomer _withPaymentTerm(CreatedCustomer created) {
    final term = _chosenPaymentTerm();
    if (term == null) return created;
    return CreatedCustomer(
      id: created.id,
      name: created.name,
      paymentTermId: term.id,
      paymentTermName: term.name,
    );
  }

  QuotationLookupOption? _chosenPaymentTerm() {
    final id = _paymentTermId?.trim() ?? '';
    if (id.isEmpty) return null;
    final terms = context.read<CustomerCreateCubit>().state.paymentTerms;
    for (final term in terms) {
      if (term.id == id) return term;
    }
    return QuotationLookupOption(id: id, name: '');
  }

  CreateCustomerDraft _draft(String name) {
    return CreateCustomerDraft(
      name: name,
      representativeName: _representativeCtrl.text.trim(),
      paymentTermId: _paymentTermId ?? '',
      paymentMethodId: _paymentMethodId ?? '',
      countryId: _countryId ?? '',
      governmentId: _governmentId ?? '',
      phoneNumber: _phoneCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
    );
  }

  void _showError(String message) {
    if (!mounted) return;
    setState(() {
      _saving = false;
      _error = message;
    });
  }

  void _onCountry(String? value) {
    setState(() {
      _countryId = value;
      _governmentId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * 0.9;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 480, maxHeight: height),
        child: CreateCustomerDialogBody(
          nameCtrl: _nameCtrl,
          representativeCtrl: _representativeCtrl,
          addressCtrl: _addressCtrl,
          phoneCtrl: _phoneCtrl,
          nameError: _nameError,
          paymentTermId: _paymentTermId,
          paymentMethodId: _paymentMethodId,
          countryId: _countryId,
          governmentId: _governmentId,
          saving: _saving,
          errorText: _error,
          onPaymentTerm: (value) => setState(() => _paymentTermId = value),
          onPaymentMethod: (value) => setState(() => _paymentMethodId = value),
          onCountry: _onCountry,
          onGovernment: (value) => setState(() => _governmentId = value),
          onClose: () => Navigator.of(context).pop(),
          onSave: _saving ? null : _save,
        ),
      ),
    );
  }
}
