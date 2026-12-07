class HistoryStorage {
  final List<String> _items = [];

  List<String> get items => List.unmodifiable(_items);

  void add(String password) => _items.insert(0, password);

  void remove(String password) => _items.remove(password);

  void clear() => _items.clear();
}
