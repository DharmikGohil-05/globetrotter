import 'package:flutter/material.dart';
import '../models/trip.dart';
import '../constants/colors.dart';
import '../constants/styles.dart';
import '../services/storage_service.dart';

class AddTripBottomSheet extends StatefulWidget {
  final Trip? initialTrip;
  final Function(Trip) onSave;

  const AddTripBottomSheet({
    Key? key,
    this.initialTrip,
    required this.onSave,
  }) : super(key: key);

  @override
  State<AddTripBottomSheet> createState() => _AddTripBottomSheetState();
}

class _AddTripBottomSheetState extends State<AddTripBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  
  late String _name;
  late String _destination;
  late DateTime _startDate;
  late DateTime _endDate;
  late int _stopsCount;
  late double _budget;
  late double _spent;

  @override
  void initState() {
    super.initState();
    if (widget.initialTrip != null) {
      _name = widget.initialTrip!.name;
      _destination = widget.initialTrip!.destination;
      _startDate = widget.initialTrip!.startDate;
      _endDate = widget.initialTrip!.endDate;
      _stopsCount = widget.initialTrip!.stopsCount;
      _budget = widget.initialTrip!.budget;
      _spent = widget.initialTrip!.spent;
    } else {
      _name = '';
      _destination = '';
      _startDate = DateTime.now().add(const Duration(days: 7));
      _endDate = DateTime.now().add(const Duration(days: 14));
      _stopsCount = 2;
      _budget = 2500.0;
      _spent = 0.0;
    }
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  Future<void> _selectStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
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
    if (picked != null) {
      setState(() {
        _startDate = picked;
        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate.add(const Duration(days: 7));
        }
      });
    }
  }

  Future<void> _selectEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate,
      firstDate: _startDate,
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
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
    if (picked != null) {
      setState(() {
        _endDate = picked;
      });
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      
      final storage = StorageService();
      final imagePath = widget.initialTrip?.imagePath ?? storage.getImagePathForDestination(_destination);

      final trip = Trip(
        id: widget.initialTrip?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        name: _name,
        destination: _destination,
        startDate: _startDate,
        endDate: _endDate,
        stopsCount: _stopsCount,
        budget: _budget,
        spent: _spent,
        imagePath: imagePath,
      );
      
      widget.onSave(trip);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialTrip != null;

    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: const BoxDecoration(
        color: AppColors.warmCream,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header Drag Handle & Title
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppColors.mutedGray.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEditing ? 'Edit Travel Plan' : 'Plan New Journey',
                    style: AppStyles.titleSerif(fontSize: 24),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.mutedGray),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Trip Name
              TextFormField(
                initialValue: _name,
                decoration: InputDecoration(
                  labelText: 'Journey Name',
                  labelStyle: AppStyles.bodySans(color: AppColors.mutedGray),
                  filled: true,
                  fillColor: AppColors.softWhite,
                  border: OutlineInputBorder(
                    borderRadius: AppStyles.radiusMd,
                    borderSide: BorderSide(color: AppColors.softSage.withOpacity(0.4)),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderRadius: AppStyles.radiusMd,
                    borderSide: BorderSide(color: AppColors.sageGreen, width: 1.5),
                  ),
                ),
                style: AppStyles.bodySans(fontSize: 15, fontWeight: FontWeight.w500),
                validator: (val) => val == null || val.isEmpty ? 'Please name your journey' : null,
                onSaved: (val) => _name = val ?? '',
              ),
              const SizedBox(height: 16),

              // Destination
              TextFormField(
                initialValue: _destination,
                decoration: InputDecoration(
                  labelText: 'Destination',
                  labelStyle: AppStyles.bodySans(color: AppColors.mutedGray),
                  filled: true,
                  fillColor: AppColors.softWhite,
                  border: OutlineInputBorder(
                    borderRadius: AppStyles.radiusMd,
                    borderSide: BorderSide(color: AppColors.softSage.withOpacity(0.4)),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderRadius: AppStyles.radiusMd,
                    borderSide: BorderSide(color: AppColors.sageGreen, width: 1.5),
                  ),
                ),
                style: AppStyles.bodySans(fontSize: 15, fontWeight: FontWeight.w500),
                validator: (val) => val == null || val.isEmpty ? 'Where are you exploring?' : null,
                onSaved: (val) => _destination = val ?? '',
              ),
              const SizedBox(height: 16),

              // Date Selectors
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: _selectStartDate,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: AppColors.softWhite,
                          borderRadius: AppStyles.radiusMd,
                          border: Border.all(color: AppColors.softSage),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'DEPARTS',
                              style: AppStyles.bodySans(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.mutedGray),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _formatDate(_startDate),
                              style: AppStyles.bodySans(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.deepForest),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: _selectEndDate,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: AppColors.softWhite,
                          borderRadius: AppStyles.radiusMd,
                          border: Border.all(color: AppColors.softSage),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'RETURNS',
                              style: AppStyles.bodySans(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.mutedGray),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _formatDate(_endDate),
                              style: AppStyles.bodySans(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.deepForest),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Stops & Budget Row
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: _stopsCount.toString(),
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Stops',
                        labelStyle: AppStyles.bodySans(color: AppColors.mutedGray),
                        filled: true,
                        fillColor: AppColors.softWhite,
                        border: OutlineInputBorder(
                          borderRadius: AppStyles.radiusMd,
                          borderSide: BorderSide(color: AppColors.softSage.withOpacity(0.4)),
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderRadius: AppStyles.radiusMd,
                          borderSide: BorderSide(color: AppColors.sageGreen, width: 1.5),
                        ),
                      ),
                      style: AppStyles.bodySans(fontSize: 15, fontWeight: FontWeight.w500),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Specify stops';
                        final num = int.tryParse(val);
                        if (num == null || num < 0) return 'Invalid stops';
                        return null;
                      },
                      onSaved: (val) => _stopsCount = int.parse(val!),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      initialValue: _budget.toStringAsFixed(0),
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Budget (\$)',
                        labelStyle: AppStyles.bodySans(color: AppColors.mutedGray),
                        filled: true,
                        fillColor: AppColors.softWhite,
                        border: OutlineInputBorder(
                          borderRadius: AppStyles.radiusMd,
                          borderSide: BorderSide(color: AppColors.softSage.withOpacity(0.4)),
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderRadius: AppStyles.radiusMd,
                          borderSide: BorderSide(color: AppColors.sageGreen, width: 1.5),
                        ),
                      ),
                      style: AppStyles.bodySans(fontSize: 15, fontWeight: FontWeight.w500),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Enter budget';
                        final num = double.tryParse(val);
                        if (num == null || num <= 0) return 'Invalid budget';
                        return null;
                      },
                      onSaved: (val) => _budget = double.parse(val!),
                    ),
                  ),
                ],
              ),
              
              if (isEditing) ...[
                const SizedBox(height: 16),
                // Spend input (only visible when editing)
                TextFormField(
                  initialValue: _spent.toStringAsFixed(0),
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Amount Spent (\$)',
                    labelStyle: AppStyles.bodySans(color: AppColors.mutedGray),
                    filled: true,
                    fillColor: AppColors.softWhite,
                    border: OutlineInputBorder(
                      borderRadius: AppStyles.radiusMd,
                      borderSide: BorderSide(color: AppColors.softSage.withOpacity(0.4)),
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderRadius: AppStyles.radiusMd,
                      borderSide: BorderSide(color: AppColors.sageGreen, width: 1.5),
                    ),
                  ),
                  style: AppStyles.bodySans(fontSize: 15, fontWeight: FontWeight.w500),
                  validator: (val) {
                    if (val == null || val.isEmpty) return 'Enter amount spent';
                    final num = double.tryParse(val);
                    if (num == null || num < 0) return 'Invalid spend';
                    return null;
                  },
                  onSaved: (val) => _spent = double.parse(val!),
                ),
              ],
              
              const SizedBox(height: 24),

              // Action Buttons Row
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.sageGreen,
                    foregroundColor: AppColors.softWhite,
                    shape: const RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
                    elevation: 0,
                  ),
                  child: Text(
                    isEditing ? 'Update Travel Plan' : 'Confirm Itinerary',
                    style: AppStyles.bodySans(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.softWhite,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
