import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EditProfileScreen extends StatefulWidget {
  final String currentName;
  final String currentPhone;
  final String currentDob;
  final String currentBloodGroup;
  final String currentAddress;

  const EditProfileScreen({
    Key? key,
    required this.currentName,
    this.currentPhone = '',
    this.currentDob = '',
    this.currentBloodGroup = '',
    this.currentAddress = '',
  }) : super(key: key);

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen>
    with TickerProviderStateMixin {
  int currentStep = 0;

  late TextEditingController nameController;
  late TextEditingController phoneController;
  late TextEditingController dobController;
  late TextEditingController bloodGroupController;
  late TextEditingController addressController;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  DateTime selectedDate = DateTime.now();

  final List<String> bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'O+',
    'O-',
    'AB+',
    'AB-',
  ];
  String? selectedBloodGroup;

  final List<Map<String, dynamic>> steps = [];

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.currentName);
    phoneController = TextEditingController(text: widget.currentPhone);
    dobController = TextEditingController(text: widget.currentDob);
    bloodGroupController = TextEditingController(
      text: widget.currentBloodGroup,
    );
    addressController = TextEditingController(text: widget.currentAddress);
    selectedBloodGroup = widget.currentBloodGroup.isNotEmpty
        ? widget.currentBloodGroup
        : null;

    if (widget.currentDob.isNotEmpty) {
      try {
        final parts = widget.currentDob.split('/');
        if (parts.length == 3) {
          selectedDate = DateTime(
            int.parse(parts[2]),
            int.parse(parts[1]),
            int.parse(parts[0]),
          );
        }
      } catch (e) {
        selectedDate = DateTime.now();
      }
    } else {
      _updateDateField(selectedDate);
    }

    steps.addAll([
      {
        'label': 'Full Name',
        'controller': nameController,
        'hint': 'Enter your name',
        'icon': '👤',
        'type': 'text',
      },
      {
        'label': 'Phone Number',
        'controller': phoneController,
        'hint': 'Enter phone number',
        'icon': '📱',
        'type': 'phone',
      },
      {
        'label': 'Date of Birth',
        'controller': dobController,
        'hint': 'DD/MM/YYYY',
        'icon': '🎂',
        'type': 'date',
      },
      {
        'label': 'Blood Group',
        'controller': bloodGroupController,
        'hint': 'Select blood group',
        'icon': '🩸',
        'type': 'dropdown',
      },
      {
        'label': 'Address',
        'controller': addressController,
        'hint': 'Enter your address',
        'icon': '🏠',
        'type': 'text',
      },
    ]);

    _animController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnim = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeIn));
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));

    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    nameController.dispose();
    phoneController.dispose();
    dobController.dispose();
    bloodGroupController.dispose();
    addressController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (currentStep < steps.length - 1) {
      setState(() => currentStep++);
      _animController.reset();
      _animController.forward();
    } else {
      _saveProfile();
    }
  }

  void _previousStep() {
    if (currentStep > 0) {
      setState(() => currentStep--);
      _animController.reset();
      _animController.forward();
    }
  }

  void _updateDateField(DateTime date) {
    final formattedDate =
        '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    setState(() {
      dobController.text = formattedDate;
      selectedDate = date;
    });
  }

  Future<void> _saveProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', nameController.text);
    await prefs.setString('user_phone', phoneController.text);
    await prefs.setString('user_dob', dobController.text);
    await prefs.setString('user_blood', bloodGroupController.text);
    await prefs.setString('user_address', addressController.text);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Profile updated successfully!'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
    Navigator.pop(context);
  }

  bool _isCurrentStepValid() {
    if (currentStep == 3) {
      return selectedBloodGroup != null;
    }
    final controller =
        steps[currentStep]['controller'] as TextEditingController;
    return controller.text.trim().isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final step = steps[currentStep];
    final controller = step['controller'] as TextEditingController;
    final stepType = step['type'] as String;

    return Scaffold(
      backgroundColor: Colors.blueAccent,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 15, 20, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 28,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Personal',
                              style: GoogleFonts.lato(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              '${steps.length - currentStep} questions left',
                              style: GoogleFonts.lato(
                                fontSize: 13,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        if (currentStep > 0)
                          TextButton(
                            onPressed: _previousStep,
                            child: Text(
                              'BACK',
                              style: GoogleFonts.lato(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: _isCurrentStepValid() ? _nextStep : null,
                          child: Text(
                            currentStep == steps.length - 1 ? 'SAVE' : 'NEXT',
                            style: GoogleFonts.lato(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: _isCurrentStepValid()
                                  ? Colors.white
                                  : Colors.white54,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Content area
              Expanded(
                child: stepType == 'date'
                    ? _buildDatePickerView()
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 25),
                        child: SlideTransition(
                          position: _slideAnim,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Center(
                                  child: Text(
                                    step['icon'],
                                    style: const TextStyle(fontSize: 36),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 25),
                              Text(
                                step['label'],
                                style: GoogleFonts.lato(
                                  fontSize: 28,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Step ${currentStep + 1} of ${steps.length}',
                                style: GoogleFonts.montserrat(
                                  fontSize: 14,
                                  color: Colors.white70,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 30),
                              stepType == 'dropdown'
                                  ? _buildBloodGroupSelector()
                                  : TextField(
                                      controller: controller,
                                      textCapitalization: currentStep == 0
                                          ? TextCapitalization.words
                                          : TextCapitalization.none,
                                      keyboardType: stepType == 'phone'
                                          ? TextInputType.phone
                                          : TextInputType.text,
                                      cursorColor: Colors.white,
                                      style: GoogleFonts.lato(
                                        textStyle: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 22,
                                        ),
                                      ),
                                      decoration: InputDecoration(
                                        hintText: step['hint'],
                                        hintStyle: const TextStyle(
                                          color: Colors.white54,
                                          fontSize: 22,
                                        ),
                                        enabledBorder:
                                            const UnderlineInputBorder(
                                              borderSide: BorderSide(
                                                color: Colors.white70,
                                                width: 1.2,
                                              ),
                                            ),
                                        focusedBorder:
                                            const UnderlineInputBorder(
                                              borderSide: BorderSide(
                                                color: Colors.white,
                                                width: 2,
                                              ),
                                            ),
                                      ),
                                      onChanged: (_) => setState(() {}),
                                    ),
                            ],
                          ),
                        ),
                      ),
              ),

              // Progress bar
              Padding(
                padding: const EdgeInsets.fromLTRB(25, 0, 25, 30),
                child: Row(
                  children: List.generate(steps.length, (index) {
                    return Expanded(
                      child: Container(
                        margin: const EdgeInsets.only(right: 6),
                        height: 4,
                        decoration: BoxDecoration(
                          color: index <= currentStep
                              ? Colors.white
                              : Colors.white38,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDatePickerView() {
    return Column(
      children: [
        // Blue section with question
        Expanded(
          flex: 4,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'When is your birthday?',
                style: GoogleFonts.lato(
                  fontSize: 34,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  height: 1.3,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),

        // White section with custom date picker
        Expanded(
          flex: 5,
          child: Container(
            width: double.infinity,
            //  color: Colors.white,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  dobController.text,
                  style: GoogleFonts.lato(
                    fontSize: 28,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 148, // Height for 3 items (44 * 3 = 132 + padding)
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Day Picker
                      _buildCustomPickerColumn(
                        items: List.generate(
                          31,
                          (index) => (index + 1).toString().padLeft(2, '0'),
                        ),
                        initialItem: selectedDate.day - 1,
                        onSelectedItemChanged: (index) {
                          setState(() {
                            selectedDate = DateTime(
                              selectedDate.year,
                              selectedDate.month,
                              index + 1,
                            );
                            _updateDateField(selectedDate);
                          });
                        },
                      ),

                      // Month Picker
                      _buildCustomPickerColumn(
                        items: [
                          'Jan',
                          'Feb',
                          'Mar',
                          'Apr',
                          'May',
                          'Jun',
                          'Jul',
                          'Aug',
                          'Sep',
                          'Oct',
                          'Nov',
                          'Dec',
                        ],
                        initialItem: selectedDate.month - 1,
                        onSelectedItemChanged: (index) {
                          setState(() {
                            selectedDate = DateTime(
                              selectedDate.year,
                              index + 1,
                              selectedDate.day,
                            );
                            _updateDateField(selectedDate);
                          });
                        },
                      ),

                      // Year Picker
                      _buildCustomPickerColumn(
                        items: List.generate(
                          124,
                          (index) => (DateTime.now().year - index).toString(),
                        ),
                        initialItem: DateTime.now().year - selectedDate.year,
                        onSelectedItemChanged: (index) {
                          setState(() {
                            selectedDate = DateTime(
                              DateTime.now().year - index,
                              selectedDate.month,
                              selectedDate.day,
                            );
                            _updateDateField(selectedDate);
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCustomPickerColumn({
    required List<String> items,
    required int initialItem,
    required ValueChanged<int> onSelectedItemChanged,
  }) {
    return Expanded(
      child: Stack(
        children: [
          // Custom picker without overlay
          ListWheelScrollView.useDelegate(
            controller: FixedExtentScrollController(initialItem: initialItem),
            itemExtent: 44,
            onSelectedItemChanged: onSelectedItemChanged,
            physics: const FixedExtentScrollPhysics(),
            childDelegate: ListWheelChildBuilderDelegate(
              builder: (context, index) {
                return Container(
                  alignment: Alignment.center,
                  child: Text(
                    items[index],
                    style: GoogleFonts.lato(
                      fontSize: 22,
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              },
              childCount: items.length,
            ),
          ),

          // Top and bottom selection lines
          IgnorePointer(
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: Colors.blueAccent.withOpacity(0.5),
                    width: 2,
                  ),
                  bottom: BorderSide(
                    color: Colors.blueAccent.withOpacity(0.5),
                    width: 2,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBloodGroupSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: bloodGroups.map((group) {
            final isSelected = selectedBloodGroup == group;
            return GestureDetector(
              onTap: () {
                setState(() {
                  selectedBloodGroup = group;
                  bloodGroupController.text = group;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white
                      : Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? Colors.white : Colors.white54,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Text(
                  group,
                  style: GoogleFonts.lato(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.blueAccent : Colors.white,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}












// import 'package:flutter/material.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class EditProfileScreen extends StatefulWidget {
//   final String currentName;
//   final String currentPhone;
//   final String currentDob;
//   final String currentBloodGroup;
//   final String currentAddress;

//   const EditProfileScreen({
//     Key? key,
//     required this.currentName,
//     this.currentPhone = '',
//     this.currentDob = '',
//     this.currentBloodGroup = '',
//     this.currentAddress = '',
//   }) : super(key: key);

//   @override
//   State<EditProfileScreen> createState() => _EditProfileScreenState();
// }

// class _EditProfileScreenState extends State<EditProfileScreen>
//     with TickerProviderStateMixin {
//   int currentStep = 0;

//   late TextEditingController nameController;
//   late TextEditingController phoneController;
//   late TextEditingController dobController;
//   late TextEditingController bloodGroupController;
//   late TextEditingController addressController;

//   late AnimationController _animController;
//   late Animation<double> _fadeAnim;
//   late Animation<Offset> _slideAnim;

//   DateTime selectedDate = DateTime.now();

//   final List<String> bloodGroups = [
//     'A+',
//     'A-',
//     'B+',
//     'B-',
//     'O+',
//     'O-',
//     'AB+',
//     'AB-',
//   ];
//   String? selectedBloodGroup;

//   final List<Map<String, dynamic>> steps = [];

//   @override
//   void initState() {
//     super.initState();
//     nameController = TextEditingController(text: widget.currentName);
//     phoneController = TextEditingController(text: widget.currentPhone);
//     dobController = TextEditingController(text: widget.currentDob);
//     bloodGroupController = TextEditingController(
//       text: widget.currentBloodGroup,
//     );
//     addressController = TextEditingController(text: widget.currentAddress);
//     selectedBloodGroup = widget.currentBloodGroup.isNotEmpty
//         ? widget.currentBloodGroup
//         : null;

//     if (widget.currentDob.isNotEmpty) {
//       try {
//         final parts = widget.currentDob.split('/');
//         if (parts.length == 3) {
//           selectedDate = DateTime(
//             int.parse(parts[2]),
//             int.parse(parts[1]),
//             int.parse(parts[0]),
//           );
//         }
//       } catch (e) {
//         selectedDate = DateTime.now();
//       }
//     } else {
//       _updateDateField(selectedDate);
//     }

//     steps.addAll([
//       {
//         'label': 'Full Name',
//         'controller': nameController,
//         'hint': 'Enter your name',
//         'icon': '👤',
//         'type': 'text',
//       },
//       {
//         'label': 'Phone Number',
//         'controller': phoneController,
//         'hint': 'Enter phone number',
//         'icon': '📱',
//         'type': 'phone',
//       },
//       {
//         'label': 'Date of Birth',
//         'controller': dobController,
//         'hint': 'DD/MM/YYYY',
//         'icon': '🎂',
//         'type': 'date',
//       },
//       {
//         'label': 'Blood Group',
//         'controller': bloodGroupController,
//         'hint': 'Select blood group',
//         'icon': '🩸',
//         'type': 'dropdown',
//       },
//       {
//         'label': 'Address',
//         'controller': addressController,
//         'hint': 'Enter your address',
//         'icon': '🏠',
//         'type': 'text',
//       },
//     ]);

//     _animController = AnimationController(
//       duration: const Duration(milliseconds: 500),
//       vsync: this,
//     );
//     _fadeAnim = Tween<double>(
//       begin: 0.0,
//       end: 1.0,
//     ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeIn));
//     _slideAnim = Tween<Offset>(
//       begin: const Offset(0, 0.3),
//       end: Offset.zero,
//     ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));

//     _animController.forward();
//   }

//   @override
//   void dispose() {
//     _animController.dispose();
//     nameController.dispose();
//     phoneController.dispose();
//     dobController.dispose();
//     bloodGroupController.dispose();
//     addressController.dispose();
//     super.dispose();
//   }

//   void _nextStep() {
//     if (currentStep < steps.length - 1) {
//       setState(() => currentStep++);
//       _animController.reset();
//       _animController.forward();
//     } else {
//       _saveProfile();
//     }
//   }

//   void _previousStep() {
//     if (currentStep > 0) {
//       setState(() => currentStep--);
//       _animController.reset();
//       _animController.forward();
//     }
//   }

//   void _updateDateField(DateTime date) {
//     final formattedDate =
//         '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
//     setState(() {
//       dobController.text = formattedDate;
//       selectedDate = date;
//     });
//   }

//   Future<void> _saveProfile() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString('user_name', nameController.text);
//     await prefs.setString('user_phone', phoneController.text);
//     await prefs.setString('user_dob', dobController.text);
//     await prefs.setString('user_blood', bloodGroupController.text);
//     await prefs.setString('user_address', addressController.text);

//     if (!mounted) return;

//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: const Text('Profile updated successfully!'),
//         backgroundColor: Colors.green,
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//       ),
//     );
//     Navigator.pop(context);
//   }

//   bool _isCurrentStepValid() {
//     if (currentStep == 3) {
//       return selectedBloodGroup != null;
//     }
//     final controller =
//         steps[currentStep]['controller'] as TextEditingController;
//     return controller.text.trim().isNotEmpty;
//   }

//   @override
//   Widget build(BuildContext context) {
//     final step = steps[currentStep];
//     final controller = step['controller'] as TextEditingController;
//     final stepType = step['type'] as String;

//     return Scaffold(
//       backgroundColor: Colors.blueAccent,
//       body: SafeArea(
//         child: FadeTransition(
//           opacity: _fadeAnim,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Top Bar
//               Padding(
//                 padding: const EdgeInsets.fromLTRB(20, 15, 20, 0),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Row(
//                       children: [
//                         IconButton(
//                           padding: EdgeInsets.zero,
//                           constraints: const BoxConstraints(),
//                           icon: const Icon(
//                             Icons.close,
//                             color: Colors.white,
//                             size: 28,
//                           ),
//                           onPressed: () => Navigator.pop(context),
//                         ),
//                         const SizedBox(width: 16),
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               'Personal',
//                               style: GoogleFonts.lato(
//                                 fontSize: 20,
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.white,
//                               ),
//                             ),
//                             Text(
//                               '${steps.length - currentStep} questions left',
//                               style: GoogleFonts.lato(
//                                 fontSize: 13,
//                                 color: Colors.white70,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                     Row(
//                       children: [
//                         if (currentStep > 0)
//                           TextButton(
//                             onPressed: _previousStep,
//                             child: Text(
//                               'BACK',
//                               style: GoogleFonts.lato(
//                                 fontSize: 15,
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.white,
//                                 letterSpacing: 1,
//                               ),
//                             ),
//                           ),
//                         const SizedBox(width: 8),
//                         TextButton(
//                           onPressed: _isCurrentStepValid() ? _nextStep : null,
//                           child: Text(
//                             currentStep == steps.length - 1 ? 'SAVE' : 'NEXT',
//                             style: GoogleFonts.lato(
//                               fontSize: 15,
//                               fontWeight: FontWeight.bold,
//                               color: _isCurrentStepValid()
//                                   ? Colors.white
//                                   : Colors.white54,
//                               letterSpacing: 1,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),

//               const SizedBox(height: 30),

//               // Content area
//               Expanded(
//                 child: stepType == 'date'
//                     ? _buildDatePickerView()
//                     : Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 25),
//                         child: SlideTransition(
//                           position: _slideAnim,
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Container(
//                                 width: 64,
//                                 height: 64,
//                                 decoration: BoxDecoration(
//                                   color: Colors.white.withOpacity(0.2),
//                                   borderRadius: BorderRadius.circular(16),
//                                 ),
//                                 child: Center(
//                                   child: Text(
//                                     step['icon'],
//                                     style: const TextStyle(fontSize: 36),
//                                   ),
//                                 ),
//                               ),
//                               const SizedBox(height: 25),
//                               Text(
//                                 step['label'],
//                                 style: GoogleFonts.lato(
//                                   fontSize: 28,
//                                   color: Colors.white,
//                                   fontWeight: FontWeight.w500,
//                                   letterSpacing: 1.5,
//                                 ),
//                               ),
//                               const SizedBox(height: 8),
//                               Text(
//                                 'Step ${currentStep + 1} of ${steps.length}',
//                                 style: GoogleFonts.montserrat(
//                                   fontSize: 14,
//                                   color: Colors.white70,
//                                   letterSpacing: 0.5,
//                                 ),
//                               ),
//                               const SizedBox(height: 30),
//                               stepType == 'dropdown'
//                                   ? _buildBloodGroupSelector()
//                                   : TextField(
//                                       controller: controller,
//                                       textCapitalization: currentStep == 0
//                                           ? TextCapitalization.words
//                                           : TextCapitalization.none,
//                                       keyboardType: stepType == 'phone'
//                                           ? TextInputType.phone
//                                           : TextInputType.text,
//                                       cursorColor: Colors.white,
//                                       style: GoogleFonts.lato(
//                                         textStyle: const TextStyle(
//                                           color: Colors.white,
//                                           fontSize: 22,
//                                         ),
//                                       ),
//                                       decoration: InputDecoration(
//                                         hintText: step['hint'],
//                                         hintStyle: const TextStyle(
//                                           color: Colors.white54,
//                                           fontSize: 22,
//                                         ),
//                                         enabledBorder:
//                                             const UnderlineInputBorder(
//                                           borderSide: BorderSide(
//                                             color: Colors.white70,
//                                             width: 1.2,
//                                           ),
//                                         ),
//                                         focusedBorder:
//                                             const UnderlineInputBorder(
//                                           borderSide: BorderSide(
//                                             color: Colors.white,
//                                             width: 2,
//                                           ),
//                                         ),
//                                       ),
//                                       onChanged: (_) => setState(() {}),
//                                     ),
//                             ],
//                           ),
//                         ),
//                       ),
//               ),

//               // Progress bar
//               Padding(
//                 padding: const EdgeInsets.fromLTRB(25, 0, 25, 30),
//                 child: Row(
//                   children: List.generate(steps.length, (index) {
//                     return Expanded(
//                       child: Container(
//                         margin: const EdgeInsets.only(right: 6),
//                         height: 4,
//                         decoration: BoxDecoration(
//                           color: index <= currentStep
//                               ? Colors.white
//                               : Colors.white38,
//                           borderRadius: BorderRadius.circular(2),
//                         ),
//                       ),
//                     );
//                   }),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildDatePickerView() {
//     return Column(
//       children: [
//         // Blue section with question - 40% of screen
//         Expanded(
//           flex: 4,
//           child: Center(
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 40),
//               child: Text(
//                 'When is your birthday?',
//                 style: GoogleFonts.lato(
//                   fontSize: 34,
//                   color: Colors.white,
//                   fontWeight: FontWeight.w500,
//                   height: 1.3,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//             ),
//           ),
//         ),

//         // White section with date picker - 60% of screen
//         Expanded(
//           flex: 6,
//           child: Container(
//             width: double.infinity,
//             decoration: const BoxDecoration(
//               color: Color(0xFFF5F5F5),
//               borderRadius: BorderRadius.only(
//                 topLeft: Radius.circular(30),
//                 topRight: Radius.circular(30),
//               ),
//             ),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 const SizedBox(height: 40),
                
//                 // Date Picker Container with proper alignment
//                 SizedBox(
//                   height: 200,
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       // Day Picker
//                       SizedBox(
//                         width: 80,
//                         child: _buildCustomPickerColumn(
//                           items: List.generate(
//                             31,
//                             (index) => (index + 1).toString().padLeft(2, '0'),
//                           ),
//                           initialItem: selectedDate.day - 1,
//                           onSelectedItemChanged: (index) {
//                             setState(() {
//                               selectedDate = DateTime(
//                                 selectedDate.year,
//                                 selectedDate.month,
//                                 index + 1,
//                               );
//                               _updateDateField(selectedDate);
//                             });
//                           },
//                         ),
//                       ),

//                       const SizedBox(width: 20),

//                       // Month Picker
//                       SizedBox(
//                         width: 80,
//                         child: _buildCustomPickerColumn(
//                           items: [
//                             'Jan',
//                             'Feb',
//                             'Mar',
//                             'Apr',
//                             'May',
//                             'Jun',
//                             'Jul',
//                             'Aug',
//                             'Sep',
//                             'Oct',
//                             'Nov',
//                             'Dec',
//                           ],
//                           initialItem: selectedDate.month - 1,
//                           onSelectedItemChanged: (index) {
//                             setState(() {
//                               selectedDate = DateTime(
//                                 selectedDate.year,
//                                 index + 1,
//                                 selectedDate.day,
//                               );
//                               _updateDateField(selectedDate);
//                             });
//                           },
//                         ),
//                       ),

//                       const SizedBox(width: 20),

//                       // Year Picker
//                       SizedBox(
//                         width: 80,
//                         child: _buildCustomPickerColumn(
//                           items: List.generate(
//                             124,
//                             (index) =>
//                                 (DateTime.now().year - index).toString(),
//                           ),
//                           initialItem:
//                               DateTime.now().year - selectedDate.year,
//                           onSelectedItemChanged: (index) {
//                             setState(() {
//                               selectedDate = DateTime(
//                                 DateTime.now().year - index,
//                                 selectedDate.month,
//                                 selectedDate.day,
//                               );
//                               _updateDateField(selectedDate);
//                             });
//                           },
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
                
//                 const SizedBox(height: 40),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildCustomPickerColumn({
//     required List<String> items,
//     required int initialItem,
//     required ValueChanged<int> onSelectedItemChanged,
//   }) {
//     return Stack(
//       alignment: Alignment.center,
//       children: [
//         // Picker
//         ListWheelScrollView.useDelegate(
//           controller: FixedExtentScrollController(initialItem: initialItem),
//           itemExtent: 50,
//           diameterRatio: 1.5,
//           perspective: 0.003,
//           onSelectedItemChanged: onSelectedItemChanged,
//           physics: const FixedExtentScrollPhysics(),
//           childDelegate: ListWheelChildBuilderDelegate(
//             builder: (context, index) {
//               return Center(
//                 child: Text(
//                   items[index],
//                   style: GoogleFonts.lato(
//                     fontSize: 22,
//                     color: Colors.black54,
//                     fontWeight: FontWeight.w400,
//                   ),
//                 ),
//               );
//             },
//             childCount: items.length,
//           ),
//         ),

//         // Selection indicator lines
//         Positioned.fill(
//           child: IgnorePointer(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Container(
//                   height: 50,
//                   decoration: BoxDecoration(
//                     border: Border(
//                       top: BorderSide(
//                         color: Colors.grey.shade300,
//                         width: 1.5,
//                       ),
//                       bottom: BorderSide(
//                         color: Colors.grey.shade300,
//                         width: 1.5,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildBloodGroupSelector() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Wrap(
//           spacing: 10,
//           runSpacing: 10,
//           children: bloodGroups.map((group) {
//             final isSelected = selectedBloodGroup == group;
//             return GestureDetector(
//               onTap: () {
//                 setState(() {
//                   selectedBloodGroup = group;
//                   bloodGroupController.text = group;
//                 });
//               },
//               child: AnimatedContainer(
//                 duration: const Duration(milliseconds: 200),
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 20,
//                   vertical: 12,
//                 ),
//                 decoration: BoxDecoration(
//                   color: isSelected
//                       ? Colors.white
//                       : Colors.white.withOpacity(0.2),
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(
//                     color: isSelected ? Colors.white : Colors.white54,
//                     width: isSelected ? 2 : 1,
//                   ),
//                 ),
//                 child: Text(
//                   group,
//                   style: GoogleFonts.lato(
//                     fontSize: 18,
//                     fontWeight: FontWeight.w600,
//                     color: isSelected ? Colors.blueAccent : Colors.white,
//                   ),
//                 ),
//               ),
//             );
//           }).toList(),
//         ),
//       ],
//     );
//   }
// }