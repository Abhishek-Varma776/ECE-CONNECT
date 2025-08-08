import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/achievement_model.dart';
// constants not used after Material 3 migration
import 'package:supabase_flutter/supabase_flutter.dart';

class AchievementCard extends StatefulWidget {
  final Achievement achievement;

  const AchievementCard({super.key, required this.achievement});

  @override
  AchievementCardState createState() => AchievementCardState();
}

class AchievementCardState extends State<AchievementCard> {
  final supabase = Supabase.instance.client;
  late String? currentUserId;

  @override
  void initState() {
    super.initState();
    currentUserId = supabase.auth.currentUser?.id;
  }

  bool get isLiked {
    return widget.achievement.likes.contains(currentUserId);
  }

  Future<void> _likeAchievement() async {
    final newLikes = [...widget.achievement.likes, currentUserId];
    final res = await supabase
        .from('achievements')
        .update({'likes': newLikes})
        .eq('id', widget.achievement.id);

    if (res.error == null) {
      setState(() {
        // widget.achievement.likes = newLikes; // Remove this line
      });
    }
  }

  Future<void> _unlikeAchievement() async {
    final newLikes = [...widget.achievement.likes]..remove(currentUserId);
    final res = await supabase
        .from('achievements')
        .update({'likes': newLikes})
        .eq('id', widget.achievement.id);

    if (res.error == null) {
      setState(() {
        // widget.achievement.likes = newLikes; // Remove this line
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.achievement.user;
    final colorScheme = Theme.of(context).colorScheme;
    final onSurfaceVariant = colorScheme.onSurfaceVariant;

    return Card(
      margin: const EdgeInsets.only(right: 16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {},
        child: Container(
          width: 300,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            // User Info
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                    backgroundColor: colorScheme.primaryContainer,
                  backgroundImage: user?.profilePhotoUrl != null
                      ? NetworkImage(user!.profilePhotoUrl!)
                      : null,
                  child: user?.profilePhotoUrl == null
                        ? Icon(Icons.person, color: colorScheme.onPrimaryContainer)
                      : null,
                ),
                const SizedBox(width: 8),
                Text(
                  user?.name ?? "Unknown",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(
                    isLiked ? Icons.favorite : Icons.favorite_border,
                      color: isLiked ? colorScheme.error : onSurfaceVariant,
                  ),
                  onPressed: () {
                    isLiked ? _unlikeAchievement() : _likeAchievement();
                  },
                )
              ],
            ),
            const SizedBox(height: 12),

            // Title
            Text(
              widget.achievement.title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),

            // Description
            Text(
              widget.achievement.description ?? "",
                style: TextStyle(color: onSurfaceVariant),
            ),
            const SizedBox(height: 12),

            // Date
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 16),
                const SizedBox(width: 4),
                Text(
                  DateFormat.yMMMd().format(widget.achievement.date),
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Likes
            Row(
              children: [
                const Icon(Icons.thumb_up, size: 16),
                const SizedBox(width: 4),
                Text(
                  '${widget.achievement.likes.length} likes',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  }
}
