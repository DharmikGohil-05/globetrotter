import 'package:flutter/material.dart';
import '../models/trip.dart';
import '../constants/colors.dart';
import '../constants/styles.dart';
import '../services/storage_service.dart';

class CreateTripScreen extends StatefulWidget {
  const CreateTripScreen({Key? key}) : super(key: key);

  @override
  State<CreateTripScreen> createState() => _CreateTripScreenState();
}

class _CreateTripScreenState extends State<CreateTripScreen> {
  final _formKey = GlobalKey<FormState>();
  
  String _name = '';
  String _description = '';
  DateTime _startDate = DateTime.now().add(const Duration(days: 14));
  DateTime _endDate = DateTime.now().add(const Duration(days: 21));
  
  // Available images to pick from as cover photos
  final List<String> _coverOptions = [
    'assets/images/amalfi.png',
    'assets/images/kyoto.png',
    'assets/images/chamonix.png',
    'assets/images/reykjavik.png',
  ];
  late String _selectedCover;

  @override
  void initState() {
    super.initState();
    _selectedCover = _coverOptions[0];
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  Future<void> _selectDateRange() async {
    final pickedRange = await showDateRangePicker(
      context: context,
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.sageGreen,
              onPrimary: AppColors.softWhite,
              surface: AppColors.warmCream,
              onSurface: AppColors.deepForest,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedRange != null) {
      setState(() {
        _startDate = pickedRange.start;
        _endDate = pickedRange.end;
      });
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      
      final storage = StorageService();
      
      // Auto-extract destination from name if needed, or leave it general
      String destination = 'Multi-city Journey';
      if (_name.toLowerCase().contains('italy') || _name.toLowerCase().contains('amalfi')) {
        destination = 'Amalfi Coast, Italy';
      } else if (_name.toLowerCase().contains('japan') || _name.toLowerCase().contains('kyoto')) {
        destination = 'Kyoto, Japan';
      } else if (_name.toLowerCase().contains('france') || _name.toLowerCase().contains('chamonix') || _name.toLowerCase().contains('paris')) {
        destination = 'Paris, France';
      } else if (_name.toLowerCase().contains('iceland') || _name.toLowerCase().contains('reykjavik')) {
        destination = 'Reykjavik, Iceland';
      }

      final newTrip = Trip(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _name,
        destination: destination,
        startDate: _startDate,
        endDate: _endDate,
        budget: 4500.0, // Default budget cap
        spent: 0.0,
        imagePath: _selectedCover,
        description: _description,
        stops: [],
      );

      storage.addTrip(newTrip);
      
      // Show elegant success snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Journey "${newTrip.name}" created successfully.',
            style: AppStyles.bodySans(color: AppColors.softWhite),
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
        ),
      );

      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth >= 900;

    // Shared: Cover Photo Picker
    Widget coverPicker() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('SELECT COVER PHOTOGRAPHY',
              style: AppStyles.bodySans(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.mutedGray, letterSpacing: 1.0)),
          const SizedBox(height: 16),
          // Selected large preview
          ClipRRect(
            borderRadius: AppStyles.radiusLg,
            child: AspectRatio(
              aspectRatio: isDesktop ? 3 / 4 : 16 / 9,
              child: Image.asset(_selectedCover, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: 16),
          // Thumbnail row
          Row(
            children: _coverOptions.map((path) {
              final bool selected = _selectedCover == path;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedCover = path),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: AppStyles.radiusSm,
                      border: Border.all(
                        color: selected ? AppColors.sageGreen : Colors.transparent,
                        width: 2.5,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.all(Radius.circular(6)),
                      child: Image.asset(path, fit: BoxFit.cover),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      );
    }

    // Shared: Form fields
    Widget formFields() {
      return Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('CREATE YOUR PATH',
                style: AppStyles.bodySans(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.mutedGray, letterSpacing: 1.5)),
            const SizedBox(height: 8),
            Text('Wander the World.', style: AppStyles.titleSerif(fontSize: isDesktop ? 34 : 28)),
            const SizedBox(height: 28),
            TextFormField(
              decoration: InputDecoration(
                labelText: 'JOURNEY NAME',
                labelStyle: AppStyles.bodySans(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.mutedGray, letterSpacing: 0.5),
                hintText: 'e.g. Summer in the Mediterranean',
                hintStyle: AppStyles.bodySans(color: AppColors.mutedGray.withOpacity(0.5)),
                filled: true, fillColor: AppColors.softWhite,
                border: OutlineInputBorder(borderRadius: AppStyles.radiusMd, borderSide: BorderSide(color: AppColors.softSage.withOpacity(0.5))),
                focusedBorder: const OutlineInputBorder(borderRadius: AppStyles.radiusMd, borderSide: BorderSide(color: AppColors.sageGreen, width: 1.5)),
              ),
              style: AppStyles.bodySans(fontSize: 15, fontWeight: FontWeight.w600),
              validator: (val) => val == null || val.isEmpty ? 'Please name your journey' : null,
              onSaved: (val) => _name = val ?? '',
            ),
            const SizedBox(height: 20),
            TextFormField(
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'JOURNEY DESCRIPTION',
                labelStyle: AppStyles.bodySans(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.mutedGray, letterSpacing: 0.5),
                hintText: 'Describe the mood, goals, or inspirations for your travels...',
                hintStyle: AppStyles.bodySans(color: AppColors.mutedGray.withOpacity(0.5)),
                filled: true, fillColor: AppColors.softWhite,
                border: OutlineInputBorder(borderRadius: AppStyles.radiusMd, borderSide: BorderSide(color: AppColors.softSage.withOpacity(0.5))),
                focusedBorder: const OutlineInputBorder(borderRadius: AppStyles.radiusMd, borderSide: BorderSide(color: AppColors.sageGreen, width: 1.5)),
              ),
              style: AppStyles.bodySans(fontSize: 14, height: 1.4),
              onSaved: (val) => _description = val ?? '',
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: _selectDateRange,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  color: AppColors.softWhite,
                  borderRadius: AppStyles.radiusMd,
                  border: Border.all(color: AppColors.softSage.withOpacity(0.5)),
                  boxShadow: AppStyles.shadowSoft,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('JOURNEY DATES', style: AppStyles.bodySans(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.mutedGray)),
                      const SizedBox(height: 4),
                      Text('${_formatDate(_startDate)}  –  ${_formatDate(_endDate)}',
                          style: AppStyles.bodySans(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.deepForest)),
                    ]),
                    const Icon(Icons.calendar_today_outlined, size: 18, color: AppColors.sageGreen),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 36),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.deepForest,
                  foregroundColor: AppColors.softWhite,
                  shape: const RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
                  elevation: 0,
                ),
                child: Text('Curate Journey',
                    style: AppStyles.bodySans(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.softWhite, letterSpacing: 0.5)),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.deepForest, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('Curate Journey', style: AppStyles.titleSerif(fontSize: 22)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: isDesktop
            // ── Desktop: 2-column ──────────────────────────────────────
            ? Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(40),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left: Photo picker
                        Expanded(flex: 4, child: coverPicker()),
                        const SizedBox(width: 48),
                        // Right: Form
                        Expanded(flex: 6, child: formFields()),
                      ],
                    ),
                  ),
                ),
              )
            // ── Mobile: single column ──────────────────────────────────
            : SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    formFields(),
                    const SizedBox(height: 32),
                    // Mobile cover picker (horizontal scroll)
                    Text('SELECT COVER PHOTOGRAPHY',
                        style: AppStyles.bodySans(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.mutedGray, letterSpacing: 1.0)),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 100,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        itemCount: _coverOptions.length,
                        itemBuilder: (context, index) {
                          final path = _coverOptions[index];
                          final isSelected = _selectedCover == path;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedCover = path),
                            child: Container(
                              width: 100,
                              margin: const EdgeInsets.only(right: 12),
                              decoration: BoxDecoration(
                                borderRadius: AppStyles.radiusMd,
                                border: Border.all(color: isSelected ? AppColors.sageGreen : Colors.transparent, width: 3),
                              ),
                              child: ClipRRect(
                                borderRadius: AppStyles.radiusSm,
                                child: Image.asset(path, fit: BoxFit.cover),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
