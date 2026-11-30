import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lupus_app/core/shared_widgets/custom_button.dart';
import 'package:lupus_app/core/shared_widgets/custom_field.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/medical_test/presentation/views/medical_main_view.dart';

class MedicalOldTestBody extends StatefulWidget {
  const MedicalOldTestBody({super.key});

  @override
  State<MedicalOldTestBody> createState() => _MedicalOldTestBodyState();
}

class _MedicalOldTestBodyState extends State<MedicalOldTestBody> {
  final TextEditingController _doctorNameController = TextEditingController();
  final TextEditingController _testNameController = TextEditingController();
  final TextEditingController _testDateController = TextEditingController();
  final TextEditingController _testNotesController = TextEditingController();

  @override
  void dispose() {
    _doctorNameController.dispose();
    _testNameController.dispose();
    _testDateController.dispose();
    _testNotesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (pickedDate != null) {
      final String formattedDate = DateFormat('yyyy/MM/dd').format(pickedDate);

      setState(() {
        _testDateController.text = formattedDate;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: SingleChildScrollView(
        child: Column(
          children: [
            Text(
              "اسم الطبيب",
              style: Styles.textStyle18(context),
            ),
            InputField(
              label: 'اسم الطبيب',
              hint: 'أدخل اسم الطبيب',
              controller: _doctorNameController,
            ),
            SizedBox(height: 16),
            Text(
              'اسم التحليل',
              style: Styles.textStyle18(context),
            ),
            InputField(
              label: 'اسم التحليل',
              hint: 'أدخل اسم التحليل',
              controller: _testNameController,
            ),
            const SizedBox(height: 16),
            Text(
              'تاريخ التحليل',
              style: Styles.textStyle18(context),
            ),
            InputField(
              label: 'تاريخ التحليل',
              hint: 'أدخل تاريخ التحليل',
              controller: _testDateController,
              tap: () => _selectDate(context),
              suffixIcon: Icons.calendar_today,
              suffixPressed: () => _selectDate(context),
            ),
            const SizedBox(height: 16),
            Text(
              'ملف التحاليل',
              style: Styles.textStyle18(context),
            ),
            //uploadfile
            Text('*يمكنك رفع أكثر من صورة إذا كان التحليل يتكون من عدة صفحات.'),
            const SizedBox(height: 16),
            Text(
              'ملاحظات التحاليل',
              style: Styles.textStyle18(context),
            ),
            InputField(
                label: 'ملاحظات التحاليل',
                hint: 'أضف أي ملاحظات إضافية هنا...',
                minLines: 3,
                maxLines: 5,
                ),
            
            const SizedBox(height: 25),
            CustomButton(
              text: 'إضافة التحليل',
              func: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const MedicalMainView()));
              },
            ),
          ],
        ),
      ),
    );
  }
}
