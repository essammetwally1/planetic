// lib/features/events/presentation/pages/update_event_screen.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:planetic/app/app_theme.dart';
import 'package:planetic/core/services/location/lat_lng.dart';
import 'package:planetic/core/utils/utils.dart';
import 'package:planetic/core/widgets/custom_elevated_button.dart';
import 'package:planetic/core/widgets/custom_text_form_field.dart';
import 'package:planetic/features/events/domain/entities/event.dart';
import 'package:planetic/features/events/presentation/adapters/category_ui.dart';
import 'package:planetic/features/events/presentation/pages/home_screen.dart';
import 'package:planetic/features/events/presentation/provider/event_provider.dart';
import 'package:planetic/features/events/presentation/widgets/custom_create_event_row.dart';
import 'package:planetic/features/events/presentation/widgets/tab_item.dart';
import 'package:planetic/features/maps/data/location_repository_impl.dart';
import 'package:planetic/features/maps/presentation/pages/map_picker_screen.dart';
import 'package:planetic/shared/models/category_model.dart';
import 'package:planetic/shared/providers/setting_provider.dart';
import 'package:provider/provider.dart';

class UpdateEventScreen extends StatefulWidget {
  final Event event;
  const UpdateEventScreen({super.key, required this.event});

  // small helper so Create page can reuse the picker route
  static Widget openMapPicker({required LatLng initial}) => MapPickerScreen(
    initial: initial,
    isSelected: false,
    locationRepo: LocationRepositoryImpl(),
  );

  @override
  State<UpdateEventScreen> createState() => _UpdateEventScreenState();
}

class _UpdateEventScreenState extends State<UpdateEventScreen> {
  late int currentIndex;
  late TextEditingController titleController;
  late TextEditingController descriptionController;
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  late LatLngDto _pickedLatLng;
  late String _pickedAddress;

  @override
  void initState() {
    super.initState();
    currentIndex = int.parse(widget.event.categoryId) - 1;
    titleController = TextEditingController(text: widget.event.title);
    descriptionController = TextEditingController(
      text: widget.event.description,
    );
    selectedDate = widget.event.dateTime;
    selectedTime = TimeOfDay.fromDateTime(widget.event.dateTime);
    _pickedLatLng = widget.event.location!;
    _pickedAddress = widget.event.address ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final category = CategoryModel.list[currentIndex];
    final img = CategoryUI.imageNameFor(category);
    final bool isDark = Provider.of<SettingsProvider>(context).isDark;

    return Scaffold(
      appBar: AppBar(title: const Text('Update Event')),
      body: Padding(
        padding: const EdgeInsets.only(left: 16, bottom: 16),
        child: ListView(
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  'assets/categoreis/$img.png',
                  height: MediaQuery.sizeOf(context).height * .25,
                  width: double.infinity,
                  fit: BoxFit.fill,
                ),
              ),
            ),
            const SizedBox(height: 10),
            DefaultTabController(
              length: CategoryModel.list.length,
              child: TabBar(
                tabAlignment: TabAlignment.start,
                dividerColor: Colors.transparent,
                indicatorColor: Colors.transparent,
                isScrollable: true,
                labelPadding: const EdgeInsets.only(right: 10),
                onTap: (index) => setState(() => currentIndex = index),
                tabs: CategoryModel.list.map((c) {
                  final isSelected =
                      CategoryModel.list.indexOf(c) == currentIndex;
                  return TabItem(
                    label: c.label,
                    icon: CategoryUI.iconFor(c),
                    isSelected: isSelected,
                    selectedBackgroundColor: isDark
                        ? AppTheme.primary.withValues(alpha: .5)
                        : AppTheme.primary,
                    unSelectedBackgroundColor: isDark
                        ? AppTheme.backgroundDark
                        : AppTheme.backgroundWhite,
                    foreginSelectedColor: isDark
                        ? AppTheme.backgroundWhite
                        : AppTheme.backgroundWhite,
                    foreginUnSelectedColor: AppTheme.primary,
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Form(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomTextFormField(
                      hintText: 'Event Title',
                      iconPathName: 'titleEvent',
                      controller: titleController,
                      validator: (v) {
                        if ((v ?? '').trim().length < 10) {
                          return 'Title should more than 10 letters';
                        }
                        return null;
                      },
                      isDark: isDark,
                      label: 'Title',
                    ),
                    const SizedBox(height: 16),
                    CustomTextFormField(
                      controller: descriptionController,
                      maxLines: 4,
                      hintText: 'Event Description(optional)',
                      isDark: isDark,
                      label: 'Description',
                    ),
                    CustomCreateEventRow(
                      textTheme: textTheme,
                      label: 'Date',
                      iconName: 'date',
                      date: selectedDate,
                      onPressed: () async {
                        selectedDate = await showDatePicker(
                          context: context,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(
                            const Duration(days: 365),
                          ),
                          initialDate: selectedDate ?? DateTime.now(),
                          initialEntryMode: DatePickerEntryMode.calendarOnly,
                          builder: (context, child) {
                            return Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme: ColorScheme.light(
                                  primary: AppTheme
                                      .primary, // header and selected day
                                  onPrimary: Colors.white, // text on primary
                                  surface: isDark
                                      ? AppTheme.backgroundDark
                                      : AppTheme.backgroundWhite,
                                  onSurface: isDark
                                      ? AppTheme.backgroundWhite
                                      : AppTheme.black,
                                ),
                                dialogTheme: DialogThemeData(
                                  backgroundColor: isDark
                                      ? AppTheme.backgroundDark
                                      : AppTheme.backgroundWhite,
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );

                        setState(() {});
                      },
                    ),
                    CustomCreateEventRow(
                      textTheme: textTheme,
                      label: 'Time',
                      iconName: 'time',
                      time: selectedTime,
                      onPressed: () async {
                        selectedTime = await showTimePicker(
                          context: context,
                          initialTime: selectedTime ?? TimeOfDay.now(),
                          builder: (context, child) {
                            return Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme: ColorScheme.light(
                                  primary: AppTheme.primary,
                                  onPrimary: Colors.white,
                                  surface: isDark
                                      ? AppTheme.backgroundDark
                                      : AppTheme.backgroundWhite,
                                  onSurface: isDark
                                      ? AppTheme.backgroundWhite
                                      : AppTheme.black,
                                ),
                                timePickerTheme: TimePickerThemeData(
                                  dialBackgroundColor: isDark
                                      ? AppTheme.backgroundDark
                                      : AppTheme.backgroundWhite,
                                  dialHandColor: AppTheme.primary,
                                  hourMinuteTextColor: isDark
                                      ? AppTheme.backgroundWhite
                                      : AppTheme.black,
                                  entryModeIconColor: AppTheme.primary,
                                ),
                                dialogTheme: DialogThemeData(
                                  backgroundColor: isDark
                                      ? AppTheme.backgroundDark
                                      : AppTheme.backgroundWhite,
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );
                        setState(() {});
                      },
                    ),
                    InkWell(
                      onTap: () async {
                        final result = await Navigator.push<LatLng>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MapPickerScreen(
                              initial: LatLng(
                                _pickedLatLng.latitude,
                                _pickedLatLng.longitude,
                              ),
                              isSelected: false,
                              locationRepo: LocationRepositoryImpl(),
                            ),
                          ),
                        );
                        if (result != null) {
                          setState(() {
                            _pickedLatLng = LatLngDto(
                              result.latitude,
                              result.longitude,
                            );
                            _pickedAddress =
                                '${result.latitude.toStringAsFixed(4)}, ${result.longitude.toStringAsFixed(4)}';
                          });
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        margin: const EdgeInsets.only(top: 5, bottom: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.primary, width: 2),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: AppTheme.primary,
                              ),
                              child: SvgPicture.asset(
                                'assets/icons/pickLocation.svg',
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Tap to select other location',
                                    style: textTheme.titleMedium,
                                  ),
                                  Text(
                                    _pickedAddress,
                                    style: textTheme.titleSmall!.copyWith(
                                      color: AppTheme.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_ios,
                              color: AppTheme.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    CustomElevatedButton(
                      textElevatedButton: 'Update Event',
                      onPressed: _updateEvent,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateEvent() async {
    if (selectedDate == null || selectedTime == null) {
      Utils.showErrorMessage('Please select both date and time');
      return;
    }

    final dt = DateTime(
      selectedDate!.year,
      selectedDate!.month,
      selectedDate!.day,
      selectedTime!.hour,
      selectedTime!.minute,
    );

    final updated = widget.event.copyWith(
      userId: FirebaseAuth.instance.currentUser!.uid,
      title: titleController.text.trim(),
      description: descriptionController.text.trim(),
      categoryId: '${currentIndex + 1}',
      dateTime: dt,
      location: _pickedLatLng,
      address: _pickedAddress,
    );

    try {
      await context.read<EventProvider>().repo.updateEvent(updated);
      await context.read<EventProvider>().getEvents();
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(HomeScreen.routeName);
      Utils.showSuccessMessage('Event Updated');
    } catch (_) {
      Utils.showErrorMessage('Failed to update event');
    }
  }
}
