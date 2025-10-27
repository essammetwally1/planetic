// lib/features/events/presentation/pages/create_event_screen.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:planetic/app/app_theme.dart';
import 'package:planetic/core/services/location/lat_lng.dart';
import 'package:planetic/core/services/location/location_service.dart';
import 'package:planetic/core/utils/utils.dart';
import 'package:planetic/core/widgets/custom_elevated_button.dart';
import 'package:planetic/core/widgets/custom_text_form_field.dart';
import 'package:planetic/features/events/domain/entities/event.dart';
import 'package:planetic/features/events/presentation/adapters/category_ui.dart';
import 'package:planetic/features/events/presentation/pages/home_screen.dart';
import 'package:planetic/features/events/presentation/pages/update_event_screen.dart';
import 'package:planetic/features/events/presentation/provider/event_provider.dart';
import 'package:planetic/features/events/presentation/widgets/custom_create_event_row.dart';
import 'package:planetic/features/events/presentation/widgets/tab_item.dart';
import 'package:planetic/features/events/presentation/widgets/location_picker_tile.dart';
import 'package:planetic/shared/models/category_model.dart';
import 'package:planetic/shared/providers/setting_provider.dart';
import 'package:provider/provider.dart';

class CreateEventScreen extends StatefulWidget {
  static const String routeName = '/createevent';
  const CreateEventScreen({super.key});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  int currentIndex = 0;
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final FocusNode titleFocusNode = FocusNode();
  final FocusNode descriptionFocusNode = FocusNode();
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  bool isLoading = false;
  final GlobalKey<FormState> globalKey = GlobalKey<FormState>();
  LatLngDto? _pickedLatLng;
  String? _pickedAddress;
  bool _isGettingLocation = true;
  LocationState? _locationState;

  @override
  void initState() {
    super.initState();
    _getDeviceLatLng();
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    titleFocusNode.dispose();
    descriptionFocusNode.dispose();
    super.dispose();
  }

  Future<void> _getDeviceLatLng() async {
    setState(() => _isGettingLocation = true);
    final LocationResult res = await LocationService.fetchDeviceLocation();
    if (!mounted) return;

    if (res.isSuccess) {
      _pickedLatLng = res.latLng!;
      _pickedAddress = await LocationService.getAddressFromLatLng(
        _pickedLatLng!,
      );
    } else {
      _pickedAddress = res.message;
      // allow fallback so user can still open map and pick manually
      if (res.state == LocationState.error ||
          res.state == LocationState.servicesDisabled) {
        _pickedLatLng = const LatLngDto(30.0444, 31.2357); // Cairo fallback
      }
    }
    setState(() {
      _isGettingLocation = false;
      _locationState = res.state;
    });
  }

  // Softer gate: if we have *any* coordinates (success or fallback), let them open the map.
  bool get _canOpenMap => _pickedLatLng != null;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final locColor = _locationState == LocationState.success
        ? AppTheme.primary
        : AppTheme.red;

    final category = CategoryModel.list[currentIndex];
    final img = CategoryUI.imageNameFor(category);
    final bool isDark = Provider.of<SettingsProvider>(context).isDark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Event'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.primary),
          onPressed: () =>
              Navigator.of(context).pushReplacementNamed(HomeScreen.routeName),
        ),
      ),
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
                key: globalKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: titleFocusNode.hasFocus ? 24 : 0),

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
                      focusNode: titleFocusNode,
                      onTap: () => setState(() {}),
                    ),
                    SizedBox(
                      height: titleFocusNode.hasFocus
                          ? 32
                          : descriptionFocusNode.hasFocus
                          ? 32
                          : 16,
                    ),

                    CustomTextFormField(
                      controller: descriptionController,
                      maxLines: 4,
                      hintText: 'Event Description(optional)',
                      isDark: isDark,
                      label: 'Description',
                      focusNode: descriptionFocusNode,
                      onTap: () => setState(() {}),
                    ),
                    SizedBox(height: descriptionFocusNode.hasFocus ? 32 : 0),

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
                                  primary: isDark
                                      ? AppTheme.primary.withValues(alpha: .5)
                                      : AppTheme.primary,
                                  onPrimary: Colors.white,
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

                    // === Location Picker (same UI, via reusable tile) ===
                    Builder(
                      builder: (context) {
                        return LocationPickerTile(
                          isBusy: _isGettingLocation,
                          canOpenMap: _canOpenMap,
                          onTap: () async {
                            final initial =
                                _pickedLatLng ??
                                const LatLngDto(30.0444, 31.2357);
                            final result = await Navigator.push<LatLng>(
                              context,
                              MaterialPageRoute(
                                builder: (_) => UpdateEventScreen.openMapPicker(
                                  initial: LatLng(
                                    initial.latitude,
                                    initial.longitude,
                                  ),
                                ),
                              ),
                            );
                            if (result != null && mounted) {
                              setState(() {
                                _pickedLatLng = LatLngDto(
                                  result.latitude,
                                  result.longitude,
                                );
                                _locationState = LocationState
                                    .success; // keep green border behavior
                              });
                              // Refresh subtitle address immediately
                              final addr =
                                  await LocationService.getAddressFromLatLng(
                                    _pickedLatLng!,
                                  );
                              if (!mounted) return;
                              setState(() => _pickedAddress = addr);
                            }
                          },
                          addressText: _pickedAddress,
                          accentColor: locColor,
                          textTheme: textTheme,
                        );
                      },
                    ),

                    const SizedBox(height: 16),
                    CustomElevatedButton(
                      isLoading: isLoading,
                      textElevatedButton: 'Add Event',
                      color: isDark
                          ? AppTheme.primary.withValues(alpha: .5)
                          : AppTheme.primary,
                      onPressed: _addEvent,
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

  Future<void> _addEvent() async {
    if (_pickedLatLng == null) return;
    if (!globalKey.currentState!.validate()) return;
    if (selectedDate == null || selectedTime == null) {
      Utils.showErrorMessage('Please select both date and time');
      return;
    }

    setState(() => isLoading = true);

    final dt = DateTime(
      selectedDate!.year,
      selectedDate!.month,
      selectedDate!.day,
      selectedTime!.hour,
      selectedTime!.minute,
    );

    final userId = FirebaseAuth.instance.currentUser!.uid;
    final address = await LocationService.getAddressFromLatLng(_pickedLatLng!);

    final event = Event(
      id: '', // will be set by datasource
      userId: userId,
      title: titleController.text.trim(),
      description: descriptionController.text.trim(),
      categoryId: (currentIndex + 1).toString(),
      dateTime: dt,
      location: _pickedLatLng!,
      address: address,
    );

    try {
      await context.read<EventProvider>().repo.createEvent(event);
      context.read<EventProvider>().getEvents();
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(HomeScreen.routeName);
      Utils.showSuccessMessage('Event Created Successfully');
    } catch (e) {
      Utils.showErrorMessage('Failed to create event');
      setState(() => isLoading = false);
    }
  }
}
