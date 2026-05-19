import 'package:flutter/material.dart';
import 'package:sayyr/gen_l10n/app_localizations.dart';
import 'package:sayyr/models/plan.dart';
import 'package:sayyr/services/plans_service.dart';
import 'package:sayyr/utils/theme_utils.dart';
import 'package:sayyr/widgets/input_field.dart';

class CreatePlanSheet extends StatefulWidget {
  final Function(Plan newPlan) onPlanCreated;

  const CreatePlanSheet({
    super.key,
    required this.onPlanCreated,
  });

  @override
  State<CreatePlanSheet> createState() => _CreatePlanSheetState();
}

class _CreatePlanSheetState extends State<CreatePlanSheet> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit(BuildContext sheetContext) async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });
      
      try {
        final newPlan = Plan(
          name: _nameController.text.trim(),
        );
        
        // Save to Firestore
        final success = await PlansService.savePlan(newPlan);
        
        if (!success) {
          // Handle failure
          if (mounted) {
            final l10n = AppLocalizations.of(context)!;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.errorCreatingPlan))
            );
          }
          return;
        }
        
        // Notify parent and close sheet
        widget.onPlanCreated(newPlan);
        if (mounted && sheetContext.mounted) {
          Navigator.pop(sheetContext);
        }
      } catch (e) {
        // Handle error
        if (mounted) {
          final l10n = AppLocalizations.of(context)!;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${l10n.error}: ${e.toString()}'))
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return StatefulBuilder(
      builder: (BuildContext sheetContext, StateSetter setModalState) {
        return Container(
          padding: EdgeInsets.only(bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
          height: MediaQuery.of(sheetContext).size.height * 0.6,
          decoration: BoxDecoration(
            color: ThemeUtils.getBottomSheetColor(context),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              // Header row with close and confirm buttons
              Padding(
                padding: EdgeInsets.only(top: 10, left: 16, right: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: Icon(Icons.close, color: Theme.of(context).iconTheme.color),
                      onPressed: _isLoading ? null : () => Navigator.pop(sheetContext),
                    ),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: ThemeUtils.getBorderColor(context),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    _isLoading
                      ? SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : IconButton(
                          icon: Icon(Icons.check, color: Theme.of(context).iconTheme.color),
                          onPressed: () => _handleSubmit(sheetContext),
                        ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Text(
                  l10n.createNewPlan,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'ThmanyahSans',
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomInputField(
                          label: l10n.planName,
                          controller: _nameController,
                          prefixIcon: Icons.event,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return l10n.pleaseEnterPlanName;
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}