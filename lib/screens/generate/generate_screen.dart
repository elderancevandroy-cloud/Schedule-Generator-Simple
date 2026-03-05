import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/constants.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../widgets/widgets.dart';
import '../detail/detail_screen.dart';

class GenerateScreen extends StatefulWidget {
  const GenerateScreen({super.key});

  @override
  State<GenerateScreen> createState() => _GenerateScreenState();
}

class _GenerateScreenState extends State<GenerateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _customPromptController = TextEditingController();
  
  String _selectedCategory = 'work';
  String _selectedStartTime = '09:00';
  String _selectedDuration = '8 hours';
  String _selectedBreakCount = '2';
  String _selectedPromptId = 'prompt_productive_work';
  String? _customSubject;

  bool _isGenerating = false;

  final List<String> _categories = AppConstants.categories;

  @override
  void dispose() {
    _customPromptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Generate Schedule'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(),
              const SizedBox(height: 24),

              // Prompt Selection
              _buildPromptSection(),
              const SizedBox(height: 24),

              // Category Selection
              _buildCategorySection(),
              const SizedBox(height: 24),

              // Time Configuration
              _buildTimeSection(),
              const SizedBox(height: 24),

              // Duration Configuration
              _buildDurationSection(),
              const SizedBox(height: 32),

              // Generate Button
              _buildGenerateButton(),
              const SizedBox(height: 24),

              // Tips Section
              _buildTipsSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI Schedule Generator',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Let AI create the perfect schedule for you',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPromptSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Template',
          style: AppTextStyles.subtitle1,
        ),
        const SizedBox(height: 12),
        ...AiPromptModel.predefinedPrompts.map((prompt) {
          return _PromptCard(
            prompt: prompt,
            isSelected: _selectedPromptId == prompt.id,
            onTap: () => setState(() => _selectedPromptId = prompt.id),
          );
        }),
        const SizedBox(height: 12),
        // Custom prompt input
        if (_selectedPromptId == 'prompt_custom')
          CustomTextField(
            controller: _customPromptController,
            label: 'Describe your ideal schedule',
            hint: 'E.g., A relaxing day with yoga, reading, and creative work',
            maxLines: 3,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please describe your schedule';
              }
              return null;
            },
          ),
      ],
    );
  }

  Widget _buildCategorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Category',
          style: AppTextStyles.subtitle1,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _categories.map((category) {
            final isSelected = _selectedCategory == category;
            final categoryModel = CategoryModel.predefinedCategories.firstWhere(
              (c) => c.name.toLowerCase() == category,
              orElse: () => CategoryModel.predefinedCategories.first,
            );
            
            return ChoiceChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    categoryModel.iconData,
                    size: 16,
                    color: isSelected ? Colors.white : categoryModel.colorValue,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    category[0].toUpperCase() + category.substring(1),
                  ),
                ],
              ),
              selected: isSelected,
              selectedColor: categoryModel.colorValue,
              backgroundColor: categoryModel.colorValue.withOpacity(0.1),
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : categoryModel.colorValue,
                fontWeight: FontWeight.w500,
              ),
              onSelected: (selected) {
                if (selected) {
                  setState(() => _selectedCategory = category);
                }
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildTimeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Start Time',
          style: AppTextStyles.subtitle1,
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedStartTime,
              isExpanded: true,
              icon: const Icon(Icons.access_time),
              items: AppConstants.timeSlots.map((time) {
                return DropdownMenuItem(
                  value: time,
                  child: Text(time),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedStartTime = value);
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDurationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Duration',
          style: AppTextStyles.subtitle1,
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedDuration,
              isExpanded: true,
              icon: const Icon(Icons.timer),
              items: AppConstants.durationOptions.map((duration) {
                return DropdownMenuItem(
                  value: duration,
                  child: Text(duration),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedDuration = value);
                }
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Number of Breaks',
          style: AppTextStyles.subtitle1,
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedBreakCount,
              isExpanded: true,
              icon: const Icon(Icons.coffee),
              items: AppConstants.breakCountOptions.map((count) {
                return DropdownMenuItem(
                  value: count,
                  child: Text('$count break${count != '1' ? 's' : ''}'),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedBreakCount = value);
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGenerateButton() {
    return Consumer<ScheduleProvider>(
      builder: (context, provider, child) {
        return SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: provider.isLoading ? null : _generateSchedule,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
            child: provider.isLoading
                ? const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Generating...',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  )
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.auto_awesome),
                      SizedBox(width: 12),
                      Text(
                        'Generate Schedule',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  Widget _buildTipsSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.info.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.info.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.lightbulb, color: AppColors.info, size: 20),
              SizedBox(width: 8),
              Text(
                'Tips for Better Results',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.info,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...[
            'Be specific about your goals for the day',
            'Include break times for better productivity',
            'Consider your energy levels throughout the day',
            'Add buffer time between important tasks',
          ].map((tip) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('• ', style: TextStyle(color: AppColors.info)),
                Expanded(
                  child: Text(
                    tip,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Future<void> _generateSchedule() async {
    if (!_formKey.currentState!.validate()) return;

    final prompt = _buildPrompt();
    
    final provider = context.read<ScheduleProvider>();
    final schedule = await provider.generateSchedule(
      prompt: prompt,
      category: _selectedCategory,
      startTime: _selectedStartTime,
      duration: _selectedDuration,
    );

    if (schedule != null && mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => DetailScreen(scheduleId: schedule.id),
        ),
      );
    }
  }

  String _buildPrompt() {
    final selectedPrompt = AiPromptModel.predefinedPrompts.firstWhere(
      (p) => p.id == _selectedPromptId,
    );

    if (selectedPrompt.id == 'prompt_custom') {
      return _customPromptController.text;
    }

    final values = <String, String>{
      'duration': _selectedDuration,
      'startTime': _selectedStartTime,
      'breakCount': _selectedBreakCount,
    };

    if (selectedPrompt.parameters.contains('subject')) {
      values['subject'] = _customSubject ?? _selectedCategory;
    }

    if (selectedPrompt.parameters.contains('meetingCount')) {
      values['meetingCount'] = _selectedBreakCount;
    }

    return selectedPrompt.generatePrompt(values);
  }
}

class _PromptCard extends StatelessWidget {
  final AiPromptModel prompt;
  final bool isSelected;
  final VoidCallback onTap;

  const _PromptCard({
    required this.prompt,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey.shade200,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.primary : Colors.grey.shade400,
                  width: 2,
                ),
                color: isSelected ? AppColors.primary : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    prompt.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: isSelected ? AppColors.primary : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    prompt.template,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
