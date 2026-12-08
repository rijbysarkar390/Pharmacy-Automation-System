
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'welcome_screen.dart';

class ManageMedicineScreen extends StatefulWidget {
  const ManageMedicineScreen({super.key});

  @override
  State<ManageMedicineScreen> createState() =>
      _ManageMedicineScreenState();
}

class _ManageMedicineScreenState
    extends State<ManageMedicineScreen> {
  final Color sidebarColor = const Color(0xFF075B78);
  final Color backgroundColor = const Color(0xFFE8EEEE);

  String selectedMenu = 'Manage Medicine Stock';

  final TextEditingController nameController =
  TextEditingController();

  final TextEditingController priceController =
  TextEditingController();

  final TextEditingController quantityController =
  TextEditingController();

  final TextEditingController expiryController =
  TextEditingController();

  int? selectedIndex;

  final List<Map<String, String>> medicines = [
    {
      'name': 'Seclo',
      'price': '0.16',
      'quantity': '10',
      'expiry': '11/11/2029',
    },
    {
      'name': 'Napa',
      'price': '0.19',
      'quantity': '10',
      'expiry': '08/12/2029',
    },
  ];

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    quantityController.dispose();
    expiryController.dispose();
    super.dispose();
  }

  void formatMedicineName(String value) {
    if (value.isEmpty) return;

    final formatted =
        value[0].toUpperCase() +
            value.substring(1).toLowerCase();

    if (nameController.text != formatted) {
      nameController.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(
          offset: formatted.length,
        ),
      );
    }
  }

  void clearFields() {
    nameController.clear();
    priceController.clear();
    quantityController.clear();
    expiryController.clear();

    selectedIndex = null;
  }

  bool isDuplicate(
      String name, {
        int? exceptIndex,
      }) {
    return medicines.asMap().entries.any((entry) {
      if (entry.key == exceptIndex) {
        return false;
      }

      return entry.value['name']!
          .trim()
          .toLowerCase() ==
          name.trim().toLowerCase();
    });
  }

  bool isValidDate(String value) {
    final regex = RegExp(r'^\d{2}/\d{2}/\d{4}$');

    if (!regex.hasMatch(value)) {
      return false;
    }

    final parts = value.split('/');

    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);

    if (day == null || month == null || year == null) {
      return false;
    }

    final date = DateTime(year, month, day);

    return date.day == day &&
        date.month == month &&
        date.year == year;
  }

  bool validateFields() {
    if (nameController.text.trim().isEmpty ||
        priceController.text.trim().isEmpty ||
        quantityController.text.trim().isEmpty ||
        expiryController.text.trim().isEmpty) {
      showMessage('Please fill in all fields.');
      return false;
    }

    final price = double.tryParse(
      priceController.text.trim(),
    );

    final quantity = int.tryParse(
      quantityController.text.trim(),
    );

    if (price == null || price < 0) {
      showMessage('Please enter a valid price.');
      return false;
    }

    if (quantity == null || quantity < 0) {
      showMessage('Please enter a valid quantity.');
      return false;
    }

    if (!isValidDate(expiryController.text.trim())) {
      showMessage(
        'Enter expiry date in dd/mm/yyyy format.',
      );
      return false;
    }

    return true;
  }

  void addMedicine() {
    if (!validateFields()) return;

    final name = nameController.text.trim();

    if (isDuplicate(name)) {
      showMessage(
        'This medicine already exists. '
            'Select it from the list to update.',
      );
      return;
    }

    setState(() {
      medicines.add({
        'name': name,
        'price': priceController.text.trim(),
        'quantity': quantityController.text.trim(),
        'expiry': expiryController.text.trim(),
      });

      clearFields();
    });

    showMessage('Medicine added successfully.');
  }

  void selectMedicine(int index) {
    setState(() {
      if (selectedIndex == index) {
        clearFields();
      } else {
        selectedIndex = index;

        nameController.text =
        medicines[index]['name']!;

        priceController.text =
        medicines[index]['price']!;

        quantityController.text =
        medicines[index]['quantity']!;

        expiryController.text =
        medicines[index]['expiry']!;
      }
    });
  }

  // Update selected medicine
  void updateMedicine() {
    if (selectedIndex == null) {
      showMessage('Please select a medicine first.');
      return;
    }

    if (!validateFields()) return;

    final name = nameController.text.trim();

    if (isDuplicate(
      name,
      exceptIndex: selectedIndex,
    )) {
      showMessage(
        'Another medicine with this name already exists.',
      );
      return;
    }

    setState(() {
      medicines[selectedIndex!] = {
        'name': name,
        'price': priceController.text.trim(),
        'quantity': quantityController.text.trim(),
        'expiry': expiryController.text.trim(),
      };

      clearFields();
    });

    showMessage('Medicine updated successfully.');
  }

  Future<void> deleteMedicine() async {
    if (selectedIndex == null) {
      showMessage('Please select a medicine first.');
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Confirm Delete'),
          content: const Text(
            'Are you sure you want to delete this item?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('No'),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Yes'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirm != true) return;

    setState(() {
      medicines.removeAt(selectedIndex!);
      clearFields();
    });

    showMessage('Medicine deleted successfully.');
  }

  Future<void> pickExpiryDate() async {
    DateTime initialDate = DateTime.now();

    if (isValidDate(expiryController.text)) {
      final parts = expiryController.text.split('/');

      initialDate = DateTime(
        int.parse(parts[2]),
        int.parse(parts[1]),
        int.parse(parts[0]),
      );
    }

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Select Expiry Date',
    );

    if (pickedDate != null) {
      final day =
      pickedDate.day.toString().padLeft(2, '0');

      final month =
      pickedDate.month.toString().padLeft(2, '0');

      final year = pickedDate.year.toString();

      setState(() {
        expiryController.text = '$day/$month/$year';
      });
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  void logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const WelcomeScreen(),
      ),
          (route) => false,
    );
  }

  Future<void> selectMenu(String title) async {
    final bool isMobile =
        MediaQuery.of(context).size.width < 700;

    if (isMobile) {
      Navigator.pop(context);

      await Future.delayed(
        const Duration(milliseconds: 250),
      );
    }

    if (!mounted) return;

    if (title == 'Dashboard') {
      Navigator.pop(context);
      return;
    }

    if (title == 'Manage Medicine Stock') {
      setState(() {
        selectedMenu = title;
      });
      return;
    }

    setState(() {
      selectedMenu = title;
    });

    showMessage('$title screen will be added later.');
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile =
        MediaQuery.of(context).size.width < 700;

    return Scaffold(
      backgroundColor: backgroundColor,

      drawer: isMobile
          ? Drawer(
        backgroundColor: sidebarColor,
        child: SafeArea(
          child: buildSidebar(),
        ),
      )
          : null,

      body: SafeArea(
        child: Row(
          children: [
            // Desktop sidebar
            if (!isMobile)
              SizedBox(
                width: 280,
                child: buildSidebar(),
              ),

            Expanded(
              child: Column(
                children: [
                  buildTopBar(isMobile),

                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),

                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Manage Medicine',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF17252B),
                            ),
                          ),

                          const SizedBox(height: 20),

                          buildMedicineForm(),

                          const SizedBox(height: 20),

                          buildMedicineList(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildSidebar() {
    return Container(
      color: sidebarColor,

      child: Column(
        children: [
          const SizedBox(height: 20),

          const Padding(
            padding: EdgeInsets.all(15),
            child: Row(
              children: [
                Icon(
                  Icons.local_pharmacy,
                  color: Colors.white,
                  size: 25,
                ),

                SizedBox(width: 10),

                Expanded(
                  child: Text(
                    'Pharmacy Automation System',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const Divider(color: Colors.white30),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  buildMenuItem(
                    'Dashboard',
                    Icons.dashboard_outlined,
                  ),

                  buildMenuItem(
                    'Manage Medicine Stock',
                    Icons.inventory_2_outlined,
                  ),

                  buildMenuItem(
                    'Search Medicine',
                    Icons.search,
                  ),

                  buildMenuItem(
                    'Generate Bill',
                    Icons.receipt_long_outlined,
                  ),

                  buildMenuItem(
                    'Check Expiry',
                    Icons.event_available_outlined,
                  ),

                  buildMenuItem(
                    'Sales Report',
                    Icons.analytics_outlined,
                  ),
                ],
              ),
            ),
          ),

          const Divider(color: Colors.white30),

          buildMenuItem(
            'Logout',
            Icons.logout,
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget buildMenuItem(
      String title,
      IconData icon,
      ) {
    final bool isSelected = selectedMenu == title;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 3,
      ),

      child: InkWell(
        onTap: () {
          if (title == 'Logout') {
            logout();
            return;
          }

          selectMenu(title);
        },

        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 13,
          ),

          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF31BCE0)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(5),
          ),

          child: Row(
            children: [
              Icon(
                icon,
                color: Colors.white,
                size: 19,
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildTopBar(bool isMobile) {
    return Container(
      height: 65,
      color: Colors.white,

      padding: const EdgeInsets.symmetric(
        horizontal: 15,
      ),

      child: Row(
        children: [
          if (isMobile)
            Builder(
              builder: (context) {
                return IconButton(
                  icon: const Icon(Icons.menu),
                  onPressed: () {
                    Scaffold.of(context).openDrawer();
                  },
                );
              },
            ),

          const Expanded(
            child: Center(
              child: Text(
                'Pharmacy Automation System',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),

          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.notifications_none,
            ),
          ),

          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.person_outline,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildMedicineForm() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),

      child: LayoutBuilder(
        builder: (context, constraints) {
          final bool twoColumns =
              constraints.maxWidth > 500;

          return Column(
            children: [
              if (twoColumns) ...[
                Row(
                  children: [
                    Expanded(
                      child: buildInputField(
                        'Medicine Name',
                        nameController,
                        onChanged: formatMedicineName,
                      ),
                    ),

                    const SizedBox(width: 20),

                    Expanded(
                      child: buildInputField(
                        'Price',
                        priceController,
                        isNumber: true,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                Row(
                  children: [
                    Expanded(
                      child: buildInputField(
                        'Quantity',
                        quantityController,
                        isNumber: true,
                      ),
                    ),

                    const SizedBox(width: 20),

                    Expanded(
                      child: buildInputField(
                        'Expiry Date',
                        expiryController,
                        isDate: true,
                      ),
                    ),
                  ],
                ),
              ] else ...[
                buildInputField(
                  'Medicine Name',
                  nameController,
                  onChanged: formatMedicineName,
                ),

                const SizedBox(height: 15),

                buildInputField(
                  'Price',
                  priceController,
                  isNumber: true,
                ),

                const SizedBox(height: 15),

                buildInputField(
                  'Quantity',
                  quantityController,
                  isNumber: true,
                ),

                const SizedBox(height: 15),

                buildInputField(
                  'Expiry Date',
                  expiryController,
                  isDate: true,
                ),
              ],

              const SizedBox(height: 22),

              Wrap(
                alignment: WrapAlignment.center,
                spacing: 15,
                runSpacing: 12,

                children: [
                  buildActionButton(
                    'Add',
                    Icons.add,
                    Colors.green,
                    addMedicine,
                  ),

                  buildActionButton(
                    'Update',
                    Icons.edit,
                    const Color(0xFF087C8C),
                    updateMedicine,
                  ),

                  buildActionButton(
                    'Delete',
                    Icons.delete,
                    Colors.red,
                    deleteMedicine,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget buildInputField(
      String label,
      TextEditingController controller, {
        bool isNumber = false,
        bool isDate = false,
        Function(String)? onChanged,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 8),

        TextField(
          controller: controller,
          onChanged: onChanged,

          keyboardType: isNumber
              ? const TextInputType.numberWithOptions(
            decimal: true,
          )
              : isDate
              ? TextInputType.number
              : TextInputType.text,

          inputFormatters: [
            if (isDate) ExpiryDateFormatter(),
          ],

          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFFE1E8E9),

            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 13,
            ),

            suffixIcon: isDate
                ? IconButton(
              icon: const Icon(
                Icons.calendar_month,
              ),
              onPressed: pickExpiryDate,
            )
                : null,

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(7),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget buildActionButton(
      String title,
      IconData icon,
      Color color,
      VoidCallback onPressed,
      ) {
    return ElevatedButton.icon(
      onPressed: onPressed,

      icon: Icon(
        icon,
        size: 18,
      ),

      label: Text(title),

      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,

        padding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 13,
        ),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );
  }

  Widget buildMedicineList() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),

            child: const Text(
              'Medicine List',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ),

          const SizedBox(height: 12),

          if (medicines.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                child: Text(
                  'No medicines added yet.',
                ),
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,

              child: DataTable(
                showCheckboxColumn: false,

                horizontalMargin: 12,
                columnSpacing: 0,

                headingRowHeight: 55,
                dataRowMinHeight: 55,
                dataRowMaxHeight: 55,

                headingRowColor:
                WidgetStateProperty.all(
                  const Color(0xFFDCEFE7),
                ),

                dataRowColor:
                WidgetStateProperty.resolveWith(
                      (states) {
                    if (states.contains(
                      WidgetState.selected,
                    )) {
                      return const Color(0xFFBDE8F0);
                    }

                    return const Color(0xFFE5F5E5);
                  },
                ),

                columns: const [
                  DataColumn(
                    label: SizedBox(width: 28),
                  ),

                  DataColumn(
                    label: SizedBox(
                      width: 100,
                      child: Text('Name'),
                    ),
                  ),

                  DataColumn(
                    label: SizedBox(
                      width: 100,
                      child: Text('Price'),
                    ),
                  ),

                  DataColumn(
                    label: SizedBox(
                      width: 80,
                      child: Text('Qty'),
                    ),
                  ),

                  DataColumn(
                    label: SizedBox(
                      width: 130,
                      child: Text('Expiry'),
                    ),
                  ),
                ],

                rows: medicines.asMap().entries.map(
                      (entry) {
                    final index = entry.key;
                    final medicine = entry.value;

                    final bool isSelected =
                        selectedIndex == index;

                    return DataRow(
                      selected: isSelected,

                      cells: [
                        DataCell(
                          SizedBox(
                            width: 28,
                            child: Checkbox(
                              value: isSelected,
                              activeColor:
                              const Color(0xFF7650B5),

                              shape: RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.circular(2),
                              ),

                              onChanged: (_) {
                                selectMedicine(index);
                              },
                            ),
                          ),
                        ),

                        DataCell(
                          SizedBox(
                            width: 100,
                            child: Text(
                              medicine['name']!,
                            ),
                          ),
                        ),

                        DataCell(
                          SizedBox(
                            width: 100,
                            child: Text(
                              medicine['price']!,
                            ),
                          ),
                        ),

                        DataCell(
                          SizedBox(
                            width: 80,
                            child: Text(
                              medicine['quantity']!,
                            ),
                          ),
                        ),

                        DataCell(
                          SizedBox(
                            width: 130,
                            child: Text(
                              medicine['expiry']!,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ).toList(),
              ),
            ),

          const SizedBox(height: 10),

          const Text(
            'Select a medicine to update or delete it.',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class ExpiryDateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    final digits = newValue.text.replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );

    final limitedDigits = digits.length > 8
        ? digits.substring(0, 8)
        : digits;

    final buffer = StringBuffer();

    for (int i = 0; i < limitedDigits.length; i++) {
      buffer.write(limitedDigits[i]);

      if ((i == 1 || i == 3) &&
          i != limitedDigits.length - 1) {
        buffer.write('/');
      }
    }

    final formatted = buffer.toString();

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(
        offset: formatted.length,
      ),
    );
  }
}
