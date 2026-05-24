import 'package:dynamo_dropdown/dynamo/project/commons/system/entities/dropdown_item.dart';
import 'package:flutter/material.dart';

class DynamoDropdown<T> extends StatefulWidget {
  final List<DropdownItem<T>>? items;
  final ValueChanged<T?>? onChanged;
  final String hintText;
  final double? fontSize;
  final T? value;
  final Color? dropdownColor;
  final bool? readOnly;
  final bool? required;
  final bool? recursive;
  final bool? showFilter;

  const DynamoDropdown({
    super.key,
    this.items,
    this.onChanged,
    this.value,
    this.hintText = '',
    this.fontSize = 17.0,
    this.dropdownColor,
    this.readOnly = false,
    this.required = false,
    this.recursive = false,
    this.showFilter = true,
  });

  @override
  State<DynamoDropdown<T>> createState() => _DynamoDropdownState<T>();
}

class _DynamoDropdownState<T> extends State<DynamoDropdown<T>> {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  final TextEditingController _searchController = TextEditingController();

  late List<DropdownItem<T>> _filteredItems;
  late List<DropdownItem<T>> _displayItems;

  @override
  void initState() {
    super.initState();

    if (widget.items != null) {
      if (widget.recursive!) {
        _displayItems = widget.items!;
      } else {
        _filteredItems = widget.items!;
      }
    }
  }

  // --- Recursive Tree Builder ---
  List<Widget> _buildTree(List<DropdownItem<T>> items, {int level = 0}) {
    List<Widget> nodes = [];
    for (var item in items) {
      nodes.add(
        InkWell(
          onTap: () {
            if (widget.onChanged != null) widget.onChanged!(item.value);
            _closeDropdown();
          },
          child: Padding(
            padding: EdgeInsets.only(left: (level * 20.0) + 12.0, right: 12, top: 8, bottom: 8),
            child: Row(
              children: [
                if (item.children.isNotEmpty) ...[
                  GestureDetector(
                    onTap: () {
                      setState(() => item.isExpanded = !item.isExpanded);
                      _overlayEntry?.markNeedsBuild();
                    },
                    child: Icon(
                      item.isExpanded ? Icons.arrow_drop_down_circle_outlined : Icons.arrow_circle_right_outlined,
                      size: 20,
                      color: Theme.of(context).primaryColor,
                    ),
                  )
                ] else ...[
                  const SizedBox(width: 20),
                ],
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item.label ?? "",
                    style: TextStyle(fontSize: widget.fontSize, fontFamily: 'Montserrat'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      if (item.children.isNotEmpty && item.isExpanded) {
        nodes.addAll(_buildTree(item.children, level: level + 1));
      }
    }
    return nodes;
  }

  void _openDropdown() {
    _searchController.clear();

    if (widget.items != null) {
      _filteredItems = widget.items!;
    }

    if (_overlayEntry == null) {
      if (widget.recursive!) {
        _overlayEntry = _createRecursiveOverlayEntry();
      } else {
        _overlayEntry = _createSimpleOverlayEntry();
      }
      Overlay.of(context).insert(_overlayEntry!);
    }
  }

  void _closeDropdown() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  OverlayEntry _createSimpleOverlayEntry() {
    final pos = _getDropdownPosition(preferredHeight: 300);

    final double verticalOffset = pos.goUp
        ? -(pos.availableHeight + 4) // render above the widget
        : pos.widgetSize.height + 4;

    return OverlayEntry(
      builder: (context) => Positioned(
        width: pos.widgetSize.width,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, verticalOffset),
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(8),
            color: widget.dropdownColor ?? Theme.of(context).canvasColor,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!widget.readOnly!) ...[
                  if (widget.showFilter!) ...[
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          hintText: 'Search...',
                          prefixIcon: Icon(Icons.search),
                        ),
                        onChanged: (query) {
                          setState(() {
                            if (widget.items != null) {
                              _filteredItems = widget.items!.where((item) => item.label!.toLowerCase().contains(query.toLowerCase())).toList();
                            }
                          });
                          _overlayEntry?.markNeedsBuild();
                        },
                      ),
                    ),
                  ],
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: pos.availableHeight - (widget.showFilter! ? 64 : 0)),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: _filteredItems.length,
                      itemBuilder: (context, index) {
                        final item = _filteredItems[index];
                        return ListTile(
                          title: Text(item.label!),
                          onTap: () {
                            if (widget.onChanged != null) {
                              widget.onChanged!(item.value);
                            }

                            _closeDropdown();
                          },
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  OverlayEntry _createRecursiveOverlayEntry() {
    final pos = _getDropdownPosition(preferredHeight: 380);

    final double verticalOffset = pos.goUp ? -(pos.availableHeight + 4) : pos.widgetSize.height + 4;

    return OverlayEntry(
      builder: (context) => Positioned(
        width: pos.widgetSize.width,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, verticalOffset),
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(8),
            color: widget.dropdownColor ?? Theme.of(context).canvasColor,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!widget.readOnly!) ...[
                  if (widget.showFilter!) ...[
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          hintText: 'Search...',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (query) {
                          // Simple flat search for brevity; can be made recursive if needed
                          setState(() {
                            _displayItems = widget.items!.where((item) => item.label!.toLowerCase().contains(query.toLowerCase())).toList();
                          });
                          _overlayEntry?.markNeedsBuild();
                        },
                      ),
                    ),
                  ],
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: pos.availableHeight - (widget.showFilter! ? 72 : 0)),
                    child: SingleChildScrollView(
                      child: Column(
                        children: _buildTree(_displayItems),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.recursive!) {
      String? findLabel(List<DropdownItem<T>> items, T? val) {
        for (var item in items) {
          if (item.value == val) {
            return item.label;
          }

          if (item.children.isNotEmpty) {
            final found = findLabel(item.children, val);

            if (found != null) {
              return found;
            }
          }
        }
        return null;
      }

      final selectedLabel = findLabel(widget.items ?? [], widget.value) ?? "";

      return CompositedTransformTarget(
        link: _layerLink,
        child: InkWell(
          onTap: _openDropdown,
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: widget.hintText,
              suffixIcon: Icon(
                Icons.arrow_drop_down,
                color: widget.required! ? Colors.red : null,
              ),
              contentPadding: const EdgeInsets.fromLTRB(20.0, 15.0, 20.0, 15.0),
              labelStyle: TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 20.0,
              ),
            ),
            child: Text(
              selectedLabel,
              style: TextStyle(fontFamily: 'Montserrat', fontSize: widget.fontSize!),
            ),
          ),
        ),
      );
    } else {
      final selectedLabel = widget.items != null && widget.value != null
          ? widget.items!
              .firstWhere(
                (e) => e.value == widget.value,
                orElse: () => DropdownItem(value: null, label: ''),
              )
              .label
          : "";

      return CompositedTransformTarget(
        link: _layerLink,
        child: InkWell(
          onTap: _openDropdown,
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: widget.hintText,
              suffixIcon: widget.required!
                  ? Icon(
                      Icons.arrow_drop_down,
                      color: Colors.red,
                    )
                  : Icon(Icons.arrow_drop_down),
              contentPadding: EdgeInsets.fromLTRB(20.0, 15.0, 20.0, 15.0),
              labelStyle: TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 20.0,
              ),
            ),
            child: selectedLabel == null || selectedLabel.isEmpty
                ? null
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: Text(
                      selectedLabel.isEmpty ? "" : selectedLabel,
                      style: TextStyle(fontFamily: 'Montserrat', fontSize: widget.fontSize!),
                    ),
                  ),
          ),
        ),
      );
    }
  }

  // ── Compute position metadata ─────────────────────────────────────────────
  _DropdownPosition _getDropdownPosition({double preferredHeight = 300}) {
    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final Size widgetSize = renderBox.size;
    final Offset widgetOffset = renderBox.localToGlobal(Offset.zero);
    final double screenHeight = MediaQuery.of(context).size.height;
    final double padding = MediaQuery.of(context).padding.bottom + 8;

    final double spaceBelow = screenHeight - widgetOffset.dy - widgetSize.height - padding;
    final double spaceAbove = widgetOffset.dy - padding;

    // Decide direction
    final bool goUp = spaceBelow < preferredHeight && spaceAbove > spaceBelow;

    final double availableHeight = goUp ? spaceAbove.clamp(100, preferredHeight) : spaceBelow.clamp(100, preferredHeight);

    return _DropdownPosition(
      widgetSize: widgetSize,
      goUp: goUp,
      availableHeight: availableHeight,
    );
  }
}

class _DropdownPosition {
  final Size widgetSize;
  final bool goUp;
  final double availableHeight;

  const _DropdownPosition({
    required this.widgetSize,
    required this.goUp,
    required this.availableHeight,
  });
}
