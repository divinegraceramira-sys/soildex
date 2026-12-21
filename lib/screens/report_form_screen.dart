import 'package:flutter/material.dart';

import '../models/soil_models.dart';
import '../services/api_service.dart';
import '../widgets/soil_form_widgets.dart';

class ReportFormScreen extends StatefulWidget {
  const ReportFormScreen({super.key});

  @override
  State<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();

  final List<String> _categories = [
    'Sensor / BLE Error',
    'GPS / Map Issue',
    'Incorrect Soil Rating',
    'App Bug',
  ];

  String _category = 'Sensor / BLE Error';
  bool _isLoading = false;
  String? _errorMessage;
  IssueReport? _submittedReport;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitReport() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final report = await ApiService.instance.createIssue(
        category: _category,
        description: _descriptionController.text.trim(),
      );

      if (!mounted) return;

      setState(() {
        _submittedReport = report;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error is ApiException
            ? error.message
            : error.toString();
        _isLoading = false;
      });
    }
  }

  void _resetForm() {
    setState(() {
      _submittedReport = null;
      _errorMessage = null;
      _category = _categories.first;
      _descriptionController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Form'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: _buildContent(),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return _buildLoadingState();
    }

    if (_submittedReport != null) {
      return _buildSuccessState();
    }

    return _buildFormState();
  }

  Widget _buildFormState() {
    return SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.report_problem_outlined,
              size: 55,
            ),
            const SizedBox(height: 12),
            Text(
              'Submit a Report',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text(
              'Tell us about a problem you experienced while using SoilDex.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            if (_errorMessage == null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'No report submitted yet. Complete the form below to send your report.',
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            if (_errorMessage != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.error_outline, color: Colors.red),
                          SizedBox(width: 8),
                          Text(
                            'Submission Failed',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(_errorMessage!),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: _submitReport,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 20),

            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Report Category',
                prefixIcon: Icon(Icons.category_outlined),
                border: OutlineInputBorder(),
              ),
              items: _categories.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _category = value);
                }
              },
            ),

            const SizedBox(height: 16),

            SoilTextField(
              controller: _descriptionController,
              label: 'Describe the Issue',
              prefixIcon: const Icon(Icons.description_outlined),
              maxLength: 5000,
              keyboardType: TextInputType.multiline,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please describe the issue.';
                }
                if (value.trim().length < 10) {
                  return 'Please provide at least 10 characters.';
                }
                return null;
              },
            ),

            const SizedBox(height: 20),

            SoilPrimaryButton(
              label: 'Submit Report',
              onPressed: _submitReport,
              isLoading: _isLoading,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircularProgressIndicator(),
        SizedBox(height: 20),
        Text(
          'Submitting your report...',
          style: TextStyle(fontSize: 18),
        ),
        SizedBox(height: 8),
        Text('Please wait while SoilDex processes your request.'),
      ],
    );
  }

  Widget _buildSuccessState() {
    final report = _submittedReport!;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.check_circle_outline,
          color: Colors.green,
          size: 75,
        ),
        const SizedBox(height: 16),
        Text(
          'Report Submitted Successfully!',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 12),
        Text('Your report ID is #${report.id}.'),
        const SizedBox(height: 8),
        Text('Category: ${report.category}'),
        const SizedBox(height: 24),
        SoilPrimaryButton(
          label: 'Submit Another Report',
          onPressed: _resetForm,
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Back to Dashboard'),
        ),
      ],
    );
  }
}