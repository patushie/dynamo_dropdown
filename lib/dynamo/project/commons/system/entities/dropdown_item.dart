class DropdownItem<T> {
  T? value;
  String? label;
  String? description;
  String? searchText;

  List<DropdownItem<T>> children = [];
  bool isExpanded = false;

  DropdownItem({required this.value, required this.label});

  DropdownItem.init() {
    label = "";
    value = null;
    description = "";
  }

  DropdownItem.create(String inputLabel, T inputValue, {String? descValue, String? searchTextVal, List<DropdownItem<T>>? children}) {
    label = inputLabel;
    value = inputValue;

    if (descValue != null) {
      description = descValue;
    }

    if (searchTextVal != null) {
      searchText = searchTextVal;
    }

    this.children = children ?? [];
  }

  @override
  bool operator ==(Object other) {
    bool? isEqls = false;

    if (other is DropdownItem) {
      if ((other.value != null) && (this.value != null)) {
        isEqls = other.value == this.value;
      }
    }

    return isEqls;
  }

  bool isEmpty() {
    bool empty = false;

    if (value == null) {
      empty = true;
    } else {
      if (value is num) {
        empty = (value as num) == 0;
      } else if (value is String) {
        empty = (value as String) == "";
      } else if (value is Enum) {
        empty = (value as Enum).name.toUpperCase() == 'NONE';
      }
    }

    return empty;
  }

  @override
  int get hashCode => 0;
}
