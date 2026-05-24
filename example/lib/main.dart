import 'package:dynamo_dropdown/dynamo/project/commons/system/entities/dropdown_item.dart';
import 'package:dynamo_dropdown/dynamo/project/commons/system/handlers/app_logger.dart';
import 'package:dynamo_dropdown/dynamo/project/commons/types/dynamo_dropdown.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dynamo Dropdown Example',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static AppLogger logger = AppLogger.getInstance();

  List<DropdownItem<int>>? productTypeDropdownItems;
  List<DropdownItem<TransportationSectorType>>? transportSectorTypeDropdownItems;
  List<DropdownItem<int>>? livestockTypeDropdownItems;

  int selectedProductTypeID = 0;
  ProductType? selectedProductType;
  //
  int selectedLivestockTypeID = 0;
  LivestockType? selectedLivestockType;

  TransportationSectorType selectedTransportSector = TransportationSectorType.none;

  DropdownItem<int> createCompositeDropdownItem(LivestockType livestockType) {
    DropdownItem<int> dropdownItem = DropdownItem<int>(label: livestockType.livestockTypeName!, value: livestockType.livestockTypeID);

    if (livestockType.children.isNotEmpty) {
      for (LivestockType livestockChild in livestockType.children) {
        dropdownItem.children.add(createCompositeDropdownItem(livestockChild));
      }
    }

    return dropdownItem;
  }

  @override
  Widget build(BuildContext context) {
    List<ProductType> productTypeList = buildProductTypes();

    List<LivestockType> livestockTypeList = buildLivestockTypes();

    productTypeDropdownItems = <DropdownItem<int>>[];
    productTypeDropdownItems!.add(DropdownItem<int>(label: "Un-select", value: 0));

    for (ProductType element in productTypeList) {
      productTypeDropdownItems!.add(DropdownItem<int>(label: element.productTypeName!, value: element.productTypeID));
    }

    transportSectorTypeDropdownItems = <DropdownItem<TransportationSectorType>>[];
    transportSectorTypeDropdownItems!.add(
      DropdownItem<TransportationSectorType>(label: "Un-select", value: TransportationSectorType.none),
    );

    for (TransportationSectorType element in TransportationSectorType.values) {
      transportSectorTypeDropdownItems!.add(
        DropdownItem<TransportationSectorType>(label: element.toString().replaceAll("_", " "), value: element),
      );
    }

    livestockTypeDropdownItems = <DropdownItem<int>>[];
    livestockTypeDropdownItems!.add(DropdownItem<int>(label: "Un-select", value: 0));

    for (LivestockType element in livestockTypeList) {
      DropdownItem<int> dropdownItem = createCompositeDropdownItem(element);
      livestockTypeDropdownItems!.add(dropdownItem);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dynamo Calendar Demo'),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(65.0),
          child: Container(),
        ),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Column(
              children: <Widget>[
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
                SizedBox(
                  height: 20,
                ),
                DynamoDropdown<TransportationSectorType>(
                  items: transportSectorTypeDropdownItems!,
                  hintText: 'Select Transport Sector',
                  value: selectedTransportSector,
                  onChanged: (value) {
                    selectedTransportSector = value!;
                    logger.log('+++++++++++++++++++++++++++++++++ selectedTransportSector ==>> $selectedTransportSector');

                    setState(() {});
                  },
                ),
                SizedBox(
                  height: 20,
                ),
                DynamoDropdown<int>(
                  items: livestockTypeDropdownItems!,
                  hintText: 'Select Product Type',
                  value: selectedLivestockTypeID,
                  recursive: true,
                  onChanged: (value) {
                    selectedLivestockTypeID = value!;

                    selectedLivestockType = findLivestockTypeByID(selectedLivestockTypeID, livestockTypeList);

                    logger.log('+++++++++++++++++++++++++++++++++ selectedLivestockType ==>> $selectedLivestockType');

                    setState(() {});
                  },
                  dropdownColor: Colors.white,
                ),
                SizedBox(
                  height: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<LivestockType> buildLivestockTypes() {
    List<LivestockType> livestockTypeList = <LivestockType>[];

    livestockTypeList.add(LivestockType(1, "Birds"));
    livestockTypeList.add(LivestockType(2, "Ruminants"));
    livestockTypeList.add(LivestockType(3, "Rodents"));
    livestockTypeList.add(LivestockType(4, "Fish"));

    livestockTypeList.add(LivestockType(5, "Chicken", parentLivestockTypeID: 1));
    livestockTypeList.add(LivestockType(6, "Geese", parentLivestockTypeID: 1));
    livestockTypeList.add(LivestockType(7, "Turkey", parentLivestockTypeID: 1));
    livestockTypeList.add(LivestockType(8, "Duck", parentLivestockTypeID: 1));

    livestockTypeList.add(LivestockType(9, "Goat", parentLivestockTypeID: 2));
    livestockTypeList.add(LivestockType(10, "Sheep", parentLivestockTypeID: 2));
    livestockTypeList.add(LivestockType(11, "Cattle", parentLivestockTypeID: 2));

    livestockTypeList.add(LivestockType(12, "Rabbit", parentLivestockTypeID: 3));
    livestockTypeList.add(LivestockType(13, "Squirrel", parentLivestockTypeID: 3));
    livestockTypeList.add(LivestockType(14, "Porcupine", parentLivestockTypeID: 3));

    livestockTypeList.add(LivestockType(15, "Shell Fish", parentLivestockTypeID: 4));
    livestockTypeList.add(LivestockType(16, "Scaly Fish", parentLivestockTypeID: 4));
    livestockTypeList.add(LivestockType(17, "Scaleless Fish", parentLivestockTypeID: 4));

    livestockTypeList.add(LivestockType(18, "Freshwater Fish", parentLivestockTypeID: 15));
    livestockTypeList.add(LivestockType(19, "Saltwater Fish", parentLivestockTypeID: 15));

    livestockTypeList = buildLivestockTypeTree(0, livestockTypeList);

    return livestockTypeList;
  }

  List<LivestockType> buildLivestockTypeTree(int parentLivestockTypeID, List<LivestockType> livestockTypeList) {
    List<LivestockType> bootstrappedTypeList = <LivestockType>[];

    for (LivestockType livestockType in livestockTypeList) {
      if (livestockType.parentLivestockTypeID == parentLivestockTypeID) {
        livestockType.children = buildLivestockTypeTree(livestockType.livestockTypeID!, livestockTypeList);
        bootstrappedTypeList.add(livestockType);
      }
    }

    return bootstrappedTypeList;
  }

  ProductType? findProductTypeByID(int productTypeID, List<ProductType> productTypeList) {
    ProductType? productType;

    for (ProductType element in productTypeList) {
      if (element.productTypeID == productTypeID) {
        productType = element;
        break;
      }
    }

    return productType;
  }

  LivestockType? findLivestockTypeByID(int livestockTypeID, List<LivestockType> livestockTypeList) {
    LivestockType? livestockType;

    for (LivestockType element in livestockTypeList) {
      if (element.livestockTypeID == livestockTypeID) {
        livestockType = element;
        break;
      } else if (element.children.isNotEmpty) {
        LivestockType? productType = findLivestockTypeByID(livestockTypeID, element.children);
        if (productType != null) {
          livestockType = productType;
          break;
        }
      }
    }

    return livestockType;
  }

  List<ProductType> buildProductTypes() {
    List<ProductType> productTypeList = <ProductType>[];

    productTypeList.add(ProductType(1, "Tomatoes"));
    productTypeList.add(ProductType(2, "Tuna"));
    productTypeList.add(ProductType(3, "Bread"));
    productTypeList.add(ProductType(4, "Soy Sauce"));
    productTypeList.add(ProductType(5, "Tumeric"));
    productTypeList.add(ProductType(6, "Peanut Butter"));
    productTypeList.add(ProductType(7, "Butter"));
    productTypeList.add(ProductType(8, "Milk"));
    productTypeList.add(ProductType(9, "Cheese"));

    return productTypeList;
  }
}

enum TransportationSectorType {
  none("NONE"),

  aviation("AVIATION"),

  rail("RAIL"),

  roadTransport("ROAD_TRANSPORT"),

  maritime("MARITIME");

  final String enumValue;

  const TransportationSectorType(this.enumValue);

  factory TransportationSectorType.fromPosition(int ordinalValue) {
    return values.firstWhere((e) => e.index == ordinalValue);
  }

  factory TransportationSectorType.fromName(String stringValue) {
    return values.firstWhere((e) => e.enumValue.toUpperCase() == stringValue.toUpperCase());
  }

  @override
  String toString() {
    return enumValue;
  }
}

class ProductType {
  int? productTypeID;
  String? productTypeName;

  ProductType(this.productTypeID, this.productTypeName);

  @override
  String toString() {
    return "{'productTypeID': $productTypeID, 'productTypeName': $productTypeName}";
  }
}

class LivestockType {
  int? livestockTypeID;
  String? livestockTypeName;
  int? parentLivestockTypeID;
  //
  List<LivestockType> children = <LivestockType>[];

  LivestockType(this.livestockTypeID, this.livestockTypeName, {this.parentLivestockTypeID = 0});

  @override
  String toString() {
    return "{'livestockTypeID': $livestockTypeID, 'livestockTypeName': $livestockTypeName, 'parentLivestockTypeID': $parentLivestockTypeID, 'children': $children.length}";
  }
}
