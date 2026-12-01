import 'package:flutter/foundation.dart';

class FavoriteStore {
  static final ValueNotifier<Set<int>> favorites = ValueNotifier<Set<int>>({});

  static void toggle(int id) {
    final updated = Set<int>.from(favorites.value);

    if (updated.contains(id)) {
      updated.remove(id);
    } else {
      updated.add(id);
    }

    favorites.value = updated;
  }

  static bool contains(int id) {
    return favorites.value.contains(id);
  }
}