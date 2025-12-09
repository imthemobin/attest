import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AdvancedSettings extends StatelessWidget {
  final bool showAdvanced;
  final VoidCallback onToggle;
  final String selectedModel;
  final String selectedSize;
  final int selectedCount;
  final ValueChanged<String> onModelChanged;
  final ValueChanged<String> onSizeChanged;
  final ValueChanged<int> onCountChanged;
  
  // اضافه کردن پارامتر جدید برای مدل‌ها
  final List<Map<String, String>> availableModels;

  const AdvancedSettings({
    super.key,
    required this.showAdvanced,
    required this.onToggle,
    required this.selectedModel,
    required this.selectedSize,
    required this.selectedCount,
    required this.onModelChanged,
    required this.onSizeChanged,
    required this.onCountChanged,
    required this.availableModels, // اضافه شده
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(16),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: theme.colorScheme.outline
                      .withOpacity(showAdvanced ? 0.3 : 0.1),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(showAdvanced ? 0.08 : 0.05),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.tune,
                          color: theme.colorScheme.primary,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'تنظیمات پیشرفته',
                        style: GoogleFonts.vazirmatn(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  AnimatedRotation(
                    turns: showAdvanced ? 0.5 : 0,
                    duration: const Duration(milliseconds: 300),
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            child: Container(
              height: showAdvanced ? null : 0,
              child: showAdvanced
                  ? _buildSettingsCard(theme)
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsCard(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // انتخاب مدل
          _buildModelSelector(theme),
          const SizedBox(height: 20),
          
          // انتخاب سایز
          _buildSizeSelector(theme),
          const SizedBox(height: 20),
          
          // انتخاب تعداد
          _buildCountSelector(theme),
        ],
      ),
    );
  }

  // انتخاب مدل
  Widget _buildModelSelector(ThemeData theme) {
    // ایجاد لیست آیتم‌های Dropdown
    final dropdownItems = availableModels.map((model) {
      return {
        'value': model['id']!,
        'label': '${model['name']} (${model['id']})',
      };
    }).toList();

    return _buildDropdown(
      theme,
      icon: Icons.model_training,
      title: 'مدل تولید',
      value: selectedModel,
      items: dropdownItems,
      onChanged: (value) => onModelChanged(value),
    );
  }

  // انتخاب سایز
  Widget _buildSizeSelector(ThemeData theme) {
    final sizeItems = [
      {'value': '1024x1024', 'label': 'مربعی (1024x1024)'},
      {'value': '1792x1024', 'label': 'عریض (1792x1024)'},
      {'value': '1024x1792', 'label': 'بلند (1024x1792)'},
    ];

    return _buildDropdown(
      theme,
      icon: Icons.aspect_ratio,
      title: 'اندازه تصویر',
      value: selectedSize,
      items: sizeItems,
      onChanged: (value) => onSizeChanged(value),
    );
  }

  // ویجت Dropdown عمومی
  Widget _buildDropdown(
    ThemeData theme, {
    required IconData icon,
    required String title,
    required String value,
    required List<Map<String, String>> items,
    required Function(String) onChanged,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: theme.colorScheme.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.vazirmatn(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.colorScheme.outline.withOpacity(0.2),
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: value,
                    isExpanded: true,
                    icon: Icon(Icons.arrow_drop_down,
                        color: theme.colorScheme.primary),
                    style: GoogleFonts.vazirmatn(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface,
                    ),
                    items: items.map((item) {
                      return DropdownMenuItem<String>(
                        value: item['value'],
                        child: Text(item['label']!),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      if (newValue != null) onChanged(newValue);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // انتخاب تعداد
  Widget _buildCountSelector(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.layers,
                  size: 18, color: theme.colorScheme.primary),
            ),
            const SizedBox(width: 12),
            Text(
              'تعداد تصاویر',
              style: GoogleFonts.vazirmatn(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          height: 50,
          decoration: BoxDecoration(
            color: theme.colorScheme.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.colorScheme.outline.withOpacity(0.2),
            ),
          ),
          child: Row(
            children: List.generate(4, (index) {
              final count = index + 1;
              final isSelected = selectedCount == count;

              return Expanded(
                child: GestureDetector(
                  onTap: () => onCountChanged(count),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: EdgeInsets.only(
                      left: index == 3 ? 0 : 1,
                      right: index == 0 ? 0 : 1,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? theme.colorScheme.primary
                          : Colors.transparent,
                      borderRadius: BorderRadius.only(
                        topLeft: index == 0
                            ? const Radius.circular(11)
                            : Radius.zero,
                        bottomLeft: index == 0
                            ? const Radius.circular(11)
                            : Radius.zero,
                        topRight: index == 3
                            ? const Radius.circular(11)
                            : Radius.zero,
                        bottomRight: index == 3
                            ? const Radius.circular(11)
                            : Radius.zero,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        '$count',
                        style: GoogleFonts.vazirmatn(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? Colors.white
                              : theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}