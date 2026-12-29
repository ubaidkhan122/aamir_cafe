import 'package:flutter/foundation.dart';

class FavouriteItem {
  final String title;
  final String image;
  final String price;

  FavouriteItem({
    required this.title,
    required this.image,
    required this.price,
  });
}

/// Favourite products ki list poori app mein share hoti hai.
/// Home screen aur Favourite screen dono isi ko dekhte hain.
class FavouriteManager {
  static final ValueNotifier<List<FavouriteItem>> favourites =
  ValueNotifier<List<FavouriteItem>>([]);

  static bool isFavourite(String title) {
    return favourites.value.any((item) => item.title == title);
  }

  /// Favourite mein ho to hata deta hai, na ho to add kar deta hai.
  /// Return: true agar ab favourite hai, false agar hata diya gaya.
  static bool toggle(FavouriteItem item) {
    final current = List<FavouriteItem>.from(favourites.value);
    final index = current.indexWhere((f) => f.title == item.title);

    if (index >= 0) {
      current.removeAt(index);
      favourites.value = current;
      return false;
    } else {
      current.add(item);
      favourites.value = current;
      return true;
    }
  }

  static void remove(String title) {
    favourites.value =
        favourites.value.where((f) => f.title != title).toList();
  }
}