import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:planetic/app/app_theme.dart';
import 'package:planetic/features/events/domain/entities/event.dart';
import 'package:planetic/features/events/presentation/adapters/category_ui.dart';

import 'package:planetic/shared/models/category_model.dart';

import 'package:planetic/features/events/presentation/pages/event_item_screen.dart';
import 'package:planetic/features/events/presentation/provider/event_provider.dart';
import 'package:planetic/shared/providers/setting_provider.dart';
import 'package:planetic/features/auth/presentation/provider/user_provider.dart';
import 'package:planetic/core/services/firebase/firebase_service.dart';
import 'package:provider/provider.dart';

class EventItem extends StatefulWidget {
  final Event event;
  const EventItem({super.key, required this.event});

  @override
  State<EventItem> createState() => _EventItemState();
}

class _EventItemState extends State<EventItem> {
  late bool isLoved;
  late bool isDark;

  @override
  Widget build(BuildContext context) {
    isDark = context.watch<SettingsProvider>().isDark;
    final userProvider = context.watch<UserProvider>();
    isLoved = userProvider.isFavourite(widget.event.id);

    final Size screenSize = MediaQuery.sizeOf(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    final category = CategoryModel.list[int.parse(widget.event.categoryId) - 1];

    final img = CategoryUI.imageNameFor(category);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) {
                return EventItemScreen(event: widget.event);
              }, // <-- eventModel
            ),
          );
        },
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                'assets/categoreis/$img.png',
                height: screenSize.height * .35,
                width: screenSize.width,
                fit: BoxFit.fill,
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isDark
                    ? AppTheme.backgroundDark
                    : AppTheme.backgroundWhite,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Text(
                    widget.event.dateTime.day.toString(),
                    style: textTheme.titleLarge!.copyWith(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    DateFormat(
                      'MMM',
                    ).format(widget.event.dateTime).toUpperCase(),
                    style: textTheme.titleLarge!.copyWith(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 8,
              right: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppTheme.backgroundDark
                      : AppTheme.backgroundWhite,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.event.title,
                            style: textTheme.titleMedium!.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.event.description,
                            style: textTheme.titleSmall!.copyWith(
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? AppTheme.backgroundWhite
                                  : AppTheme.primary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () async {
                        if (isLoved) {
                          userProvider.removeFromFavourites(widget.event.id);
                          // keep favourites list in sync immediately
                          context.read<EventProvider>().filterFavouriteEvents(
                            userProvider.currentUser!.favouriteEventsIds,
                          );
                          await FirebaseService.removeEventFromFavourite(
                            widget.event.id,
                          );
                        } else {
                          userProvider.addToFavourites(widget.event.id);
                          await FirebaseService.addEventToFavourite(
                            widget.event.id,
                          );
                        }
                        setState(() {}); // re-render heart
                      },
                      child: Icon(
                        isLoved
                            ? Icons.favorite_sharp
                            : Icons.favorite_outline_outlined,
                        color: AppTheme.primary,
                        size: 30,
                      ),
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
}
