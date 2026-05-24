# dynamo_dropdown

Dynamo Dropdown is a lightweight, flexible, and easily configurable Flutter widget for visualizing and selecting from a dropdown list of 
items. It has two modes: Simple (which is the default mode) and Recursive (for items in a hierarchical or tree structure, which allows 
the user to drill-down into nodes to reach and select the desired item).

Optimized for desktop, tablets, and small-screen apps; android, iOS, and web.

[![pub package](https://img.shields.io/pub/v/dynamo_dropdown.svg)](https://pub.dev/packages/dynamo_dropdown)
[![License](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)

## 🌟 Features

* Simple drop-down of Key, Value pair of items.
* A select event passes the Key.
* The Value can be any object including a widget. The allows for a great deal of possibilities.
* The recursive mode supports a hierarchical dataset, making it possible to expand and collapse nodes.

## 📦 Installation

Add the dependency to your `pubspec.yaml`:

```yaml
dependencies:
  dynamo_dropdown: ^1.0.0
```
Or run:

```flutter pub add dynamo_dropdown```

## 🚀 Usage

Import the library

```import 'package:dynamo_dropdown/dynamo_dropdown.dart';```


```
    List<DropdownItem<int>>? productTypeDropdownItems;
    
    productTypeDropdownItems = <DropdownItem<int>>[];
    productTypeDropdownItems!.add(DropdownItem<int>(label: "Un-select", value: 0));

    for (ProductType element in productTypeList) {
      productTypeDropdownItems!.add(DropdownItem<int>(label: element.productTypeName!, value: element.productTypeID));
    }
    
    
    DynamoDropdown<int>(
      items: productTypeDropdownItems!,
      hintText: 'Select Product Type',
      value: selectedProductTypeID,
      onChanged: (value) {
        selectedProductTypeID = value!;

        selectedProductType = findProductTypeByID(selectedProductTypeID, productTypeList);

        logger.log('+++++++++++++++++++++++++++++++++ selectedProductType ==>> $selectedProductType');

        setState(() {});
      },
      dropdownColor: Colors.white,
    ),
```

Implementation Tips

    ReadOnly TextFields: When using a TextField as a trigger, set readOnly: true. 
    This prevents the system keyboard from overlapping your beautiful calendar.

    Event Handling: In scheduler mode, the onShowDetailsPressed returns a list of events. 
    You can use this to show a detail sheet or a custom popup with event description details.

## 🧪 Example

A complete working example is available in /example, showcasing:

* Simple Dropdown
* Enum Dropdown
* Recursive Dropdown

## 🎥 Demo

![Dropdown Gallery](https://raw.githubusercontent.com/patushie/dynamo_dropdown/main/assets/dropdown_gallery.png)
![Simple Dropdown](https://raw.githubusercontent.com/patushie/dynamo_dropdown/main/assets/simple_dropdown.png)
![Enum Dropdown](https://raw.githubusercontent.com/patushie/dynamo_dropdown/main/assets/enum_item_dropdown.png)
![Recursive Dropdown](https://raw.githubusercontent.com/patushie/dynamo_dropdown/main/assets/recursive_dropdown.png)

## 📄 License

This project is licensed under the Apache 2.0 License - see the [LICENSE](LICENSE) file for details.

## 🤝 Contributing

Contributions, issues, and feature requests are welcome! Feel free to check the [issues page](https://github.com/patushie/dynamo_dropdown/issues).