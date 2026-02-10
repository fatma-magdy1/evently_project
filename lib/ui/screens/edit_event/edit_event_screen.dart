import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:evently_c17/firebase_utils/firestore_utility.dart';
import 'package:evently_c17/ui/model/event_dm.dart';
import 'package:evently_c17/ui/model/user_dm.dart';
import 'package:evently_c17/ui/utils/app_colors.dart';
import 'package:evently_c17/ui/utils/app_dialogs.dart';
import 'package:evently_c17/ui/utils/app_styles.dart';
import 'package:evently_c17/ui/utils/constants.dart';
import 'package:evently_c17/ui/widgets/app_textfield.dart';
import 'package:evently_c17/ui/widgets/categories_tab_bar.dart';
import 'package:evently_c17/ui/widgets/evently_button.dart';
import 'package:flutter/material.dart';

class EditEventScreen extends StatefulWidget {
  static const String routeName = "edit_event";
  final EventDM event;

  const EditEventScreen({super.key, required this.event});

  @override
  State<EditEventScreen> createState() => _EditEventScreenState();
}

class _EditEventScreenState extends State<EditEventScreen> {
  late CategoryDM selectedCategory;
  late DateTime selectedDate;
  late TimeOfDay selectedTime;
  late TextEditingController titleController;
  late TextEditingController descriptionController;

  @override
  void initState() {
    super.initState();
    selectedCategory = widget.event.categoryDM;
    selectedDate = widget.event.dateTime;
    selectedTime = TimeOfDay.fromDateTime(widget.event.dateTime);
    titleController = TextEditingController(text: widget.event.title);
    descriptionController = TextEditingController(text: widget.event.description);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.offWhite,
        appBar: AppBar(
          title: Text("Edit Event", style: AppTextStyles.black16Medium),
          centerTitle: true,
          backgroundColor: Colors.transparent,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Image.asset(
                        selectedCategory.imagePath,
                        height: MediaQuery.of(context).size.height * .25,
                      ),
                      const SizedBox(height: 16),
                      CategoriesTabBar(
                        categories: AppConstants.customCategories,
                        onChanged: (category) {
                          selectedCategory = category;
                          setState(() {});
                        },
                      ),
                      const SizedBox(height: 16),
                      Text("Title", style: AppTextStyles.black16Medium),
                      const SizedBox(height: 8),
                      AppTextField(hint: "Event Title", controller: titleController),
                      const SizedBox(height: 16),
                      Text("Description", style: AppTextStyles.black16Medium),
                      const SizedBox(height: 8),
                      AppTextField(hint: "Event Description....", minLines: 4, controller: descriptionController),
                      const SizedBox(height: 16),
                      buildChooseDateRow(),
                      const SizedBox(height: 16),
                      buildChooseTimeRow(),
                    ],
                  ),
                ),
              ),
              buildUpdateEventButton(),
            ],
          ),
        ),
      ),
    );
  }

  buildChooseDateRow() => Row(
    children: [
      Icon(Icons.calendar_month, size: 24, color: AppColors.blue),
      const SizedBox(width: 8),
      Text("Event Date", style: AppTextStyles.black16Medium),
      const SizedBox(width: 8),
      Text("${selectedDate.day}/${selectedDate.month}/${selectedDate.year}"),
      const Spacer(),
      InkWell(
        onTap: () async {
          selectedDate = await showDatePicker(
            context: context,
            firstDate: DateTime.now(),
            lastDate: DateTime.now().add(const Duration(days: 365)),
            initialDate: selectedDate,
          ) ?? selectedDate;
          setState(() {});
        },
        child: Text("Choose Date", style: AppTextStyles.blue14Regular.copyWith(decoration: TextDecoration.underline)),
      ),
    ],
  );

  buildChooseTimeRow() => Row(
    children: [
      Icon(Icons.access_time, size: 24, color: AppColors.blue),
      const SizedBox(width: 8),
      Text("Event Time", style: AppTextStyles.black16Medium),
      const SizedBox(width: 8),
      Text(" ${selectedTime.hour}:${selectedTime.minute}"),
      const Spacer(),
      InkWell(
        onTap: () async {
          selectedTime = await showTimePicker(context: context, initialTime: selectedTime) ?? selectedTime;
          setState(() {});
        },
        child: Text("Choose Time", style: AppTextStyles.blue14Regular.copyWith(decoration: TextDecoration.underline)),
      ),
    ],
  );

  buildUpdateEventButton() => EventlyButton(
    text: "Update Event",
    onPress: () async {
      showLoading(context);
      try {
        DateTime finalDateTime = DateTime(
          selectedDate.year,
          selectedDate.month,
          selectedDate.day,
          selectedTime.hour,
          selectedTime.minute,
        );

        EventDM updatedEvent = EventDM(
          id: widget.event.id,
          ownerId: widget.event.ownerId,
          categoryDM: selectedCategory,
          dateTime: finalDateTime,
          title: titleController.text,
          description: descriptionController.text,
        );

        // التعديل: لاحظ تم تغيير "Events" لـ "events" لتطابق ملف الـ utility
        await FirebaseFirestore.instance
            .collection('events')
            .doc(updatedEvent.id)
            .set(updatedEvent.toJson(), SetOptions(merge: true));

        if (!mounted) return;
        Navigator.pop(context); // قفل الـ Loading
        Navigator.pop(context); // رجوع للـ Home

      } catch (e) {
        if (!mounted) return;
        Navigator.pop(context);
        print("Update Error: $e");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    },
  );
}