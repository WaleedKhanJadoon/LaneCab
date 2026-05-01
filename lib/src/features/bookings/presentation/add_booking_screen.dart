import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../app_controller.dart';
import '../domain/booking.dart';

class AddBookingScreen extends StatefulWidget {
  final Booking? existingBooking;

  const AddBookingScreen({super.key, this.existingBooking});

  @override
  State<AddBookingScreen> createState() => _AddBookingScreenState();
}

class _AddBookingScreenState extends State<AddBookingScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _pickup = TextEditingController();
  final _dest = TextEditingController();
  final _notes = TextEditingController();
  
  String _luggageWeight = '< 5kg';
  final List<String> _luggageOptions = [
    '< 5kg',
    '5-15kg',
    '15-30kg',
    '> 30kg'
  ];
  
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  
  String _selectedCategory = '4 Seater Standard';
  final List<String> _categories = [
    '4 Seater Standard',
    '4 Seater Executive',
    '8 Seater Minibus',
    '16 Seater Minibus'
  ];

  @override
  void initState() {
    super.initState();
    if (widget.existingBooking != null) {
      final b = widget.existingBooking!;
      _name.text = b.passengerName;
      _phone.text = b.passengerPhone;
      if (b.pickups.isNotEmpty) _pickup.text = b.pickups.first.label;
      if (b.dropoffs.isNotEmpty) _dest.text = b.dropoffs.first.label;
      _selectedDate = b.time;
      _selectedTime = TimeOfDay.fromDateTime(b.time);
      _selectedCategory = b.carCategory;
      _notes.text = b.notes;
      _luggageWeight = b.luggageWeight;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _pickup.dispose();
    _dest.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null) return;
    
    if (!mounted) return;
    
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (time == null) return;

    setState(() {
      _selectedDate = date;
      _selectedTime = time;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingBooking != null;
    final hasDateTime = _selectedDate != null && _selectedTime != null;
    
    // Check if scheduled time is in future
    bool isFuture = false;
    if (hasDateTime) {
      final dt = DateTime(
        _selectedDate!.year, _selectedDate!.month, _selectedDate!.day,
        _selectedTime!.hour, _selectedTime!.minute,
      );
      if (dt.isAfter(DateTime.now())) {
        isFuture = true;
      }
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFFF8FAF9),
              const Color(0xFF006B54).withOpacity(0.04),
              const Color(0xFFF8FAF9),
            ],
          ),
        ),
        child: Column(
          children: [
            AppBar(
              title: Text(isEditing ? 'Edit Future Booking' : 'Add Booking', style: const TextStyle(color: Colors.black87)),
              backgroundColor: Colors.transparent,
              elevation: 0,
              iconTheme: const IconThemeData(color: Colors.black87),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 15)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Passenger Details', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _field(_name, 'Passenger Name', Icons.person),
                const SizedBox(height: 12),
                _field(_phone, 'Phone Number', Icons.phone),
                const SizedBox(height: 12),
                _buildCategoryDropdown(),
                const SizedBox(height: 24),
                
                const Text('Trip Route', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _autocompleteField(_pickup, 'Pickup Location', Icons.my_location, iconColor: Colors.green),
                const SizedBox(height: 12),
                _autocompleteField(_dest, 'Destination', Icons.location_on, iconColor: Colors.red),
                
                const SizedBox(height: 24),
                const Text('Schedule', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                InkWell(
                  onTap: _pickDateTime,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today, color: isFuture ? Colors.blue : Colors.black54),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            hasDateTime
                                ? DateFormat('MMM d, yyyy - h:mm a').format(
                                    DateTime(
                                      _selectedDate!.year, _selectedDate!.month, _selectedDate!.day,
                                      _selectedTime!.hour, _selectedTime!.minute,
                                    ),
                                  )
                                : 'Select Date & Time (Optional)',
                            style: TextStyle(
                              fontSize: 15,
                              color: hasDateTime ? Colors.black87 : Colors.black54,
                              fontWeight: hasDateTime ? FontWeight.w500 : FontWeight.normal,
                            ),
                          ),
                        ),
                        if (hasDateTime)
                          IconButton(
                            icon: const Icon(Icons.clear, size: 20),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () {
                              setState(() {
                                _selectedDate = null;
                                _selectedTime = null;
                              });
                            },
                          ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),
                const Text('Additional Details', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                
                // Notes Field
                TextField(
                  controller: _notes,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: 'Notes: (e.g. Near the red gate)',
                    hintStyle: const TextStyle(color: Colors.black26),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.blue.shade400, width: 2),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Luggage Weight
                const Text('Luggage Weight', style: TextStyle(fontSize: 14, color: Colors.black54)),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<String>(
                    showSelectedIcon: false,
                    segments: _luggageOptions.map((opt) => ButtonSegment(
                      value: opt,
                      label: Text(opt, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    )).toList(),
                    selected: {_luggageWeight},
                    onSelectionChanged: (Set<String> newSelection) {
                      setState(() {
                        _luggageWeight = newSelection.first;
                      });
                    },
                    style: SegmentedButton.styleFrom(
                      selectedBackgroundColor: const Color(0xFF006B54),
                      selectedForegroundColor: Colors.white,
                      backgroundColor: Colors.white,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 30),
          
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF006B54),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF006B54).withValues(alpha: 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _save,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Text(
                      isEditing 
                          ? 'Update Future Booking' 
                          : (isFuture ? 'Save to Future Bookings' : 'Start Active Booking'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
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

  Widget _field(TextEditingController c, String label, IconData icon, {Color? iconColor}) {
    return TextField(
      controller: c,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: iconColor ?? Colors.black54, size: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.blue.shade400, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        filled: true,
        fillColor: Theme.of(context).brightness == Brightness.dark ? Colors.grey.shade800 : Colors.grey.shade50,
      ),
    );
  }

  Future<Iterable<String>> _searchLocations(String query) async {
    if (query.trim().isEmpty) {
      return const Iterable<String>.empty();
    }
    
    final app = context.read<AppController>();
    final countryCode = app.session?.countryCode?.toLowerCase() ?? '';

    try {
      // Adding countrycodes parameter to restrict search to selected country
      final url = Uri.parse('https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent(query)}&format=json&addressdetails=1&limit=8&countrycodes=$countryCode');
      
      final response = await http.get(url, headers: {
        'User-Agent': 'LaneCab/1.0',
        'Accept-Language': 'en', // Prefer English results for consistency
      }).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => item['display_name'] as String).toList();
      }
    } catch (e) {
      debugPrint('Autocomplete error: $e');
    }
    return const Iterable<String>.empty();
  }

  Widget _autocompleteField(TextEditingController c, String label, IconData icon, {Color? iconColor}) {
    final focusNode = FocusNode();
    
    return Autocomplete<String>(
      optionsBuilder: (TextEditingValue textEditingValue) async {
        // Trigger as soon as the user starts typing (1+ characters)
        if (textEditingValue.text.length < 1) {
          return const Iterable<String>.empty();
        }
        return await _searchLocations(textEditingValue.text);
      },
      onSelected: (String selection) {
        c.text = selection;
      },
      fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
        if (c.text.isNotEmpty && controller.text.isEmpty) {
          controller.text = c.text;
        }
        controller.addListener(() {
          if (c.text != controller.text) {
            c.text = controller.text;
          }
        });
        
        return TextField(
          controller: controller,
          focusNode: focusNode,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: Icon(icon, color: iconColor ?? Colors.black54, size: 20),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.blue.shade400, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            filled: true,
            fillColor: Theme.of(context).brightness == Brightness.dark ? Colors.grey.shade800 : Colors.grey.shade50,
          ),
        );
      },
      optionsViewBuilder: (context, onSelected, options) {
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 4.0,
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 200.0,
              width: MediaQuery.of(context).size.width - 80,
              child: ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: options.length,
                itemBuilder: (BuildContext context, int index) {
                  final String option = options.elementAt(index);
                  return ListTile(
                    leading: const Icon(Icons.location_on, color: Colors.grey),
                    title: Text(option),
                    onTap: () {
                      onSelected(option);
                    },
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedCategory,
      decoration: InputDecoration(
        labelText: 'Car Category',
        prefixIcon: const Icon(Icons.directions_car, color: Colors.black54, size: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.blue.shade400, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      items: _categories.map((cat) {
        return DropdownMenuItem(value: cat, child: Text(cat));
      }).toList(),
      onChanged: (val) {
        if (val != null) setState(() => _selectedCategory = val);
      },
    );
  }

  Future<void> _save() async {
    final app = context.read<AppController>();
    
    DateTime timeToUse = DateTime.now();
    if (_selectedDate != null && _selectedTime != null) {
      timeToUse = DateTime(
        _selectedDate!.year, _selectedDate!.month, _selectedDate!.day,
        _selectedTime!.hour, _selectedTime!.minute,
      );
    }
    
    final isFuture = timeToUse.isAfter(DateTime.now());
    
    final bookingId = widget.existingBooking?.id ?? 'BK-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    
    final booking = Booking(
      id: bookingId,
      passengerName: _name.text.trim().isEmpty ? 'Passenger' : _name.text.trim(),
      passengerPhone: _phone.text.trim().isEmpty ? 'Unknown' : _phone.text.trim(),
      fare: widget.existingBooking?.fare ?? 0.0,
      time: timeToUse,
      status: isFuture ? BookingStatus.scheduled : BookingStatus.accepted,
      pickups: [
        TripStop(label: _pickup.text.trim().isEmpty ? 'Pickup Location' : _pickup.text.trim(), lat: 51.5077, lng: -0.1246),
      ],
      dropoffs: [
        TripStop(label: _dest.text.trim().isEmpty ? 'Dropoff Location' : _dest.text.trim(), lat: 51.47, lng: -0.4543),
      ],
      carCategory: _selectedCategory,
      notes: _notes.text.trim(),
      luggageWeight: _luggageWeight,
    );

    if (widget.existingBooking != null) {
      if (isFuture) {
        app.updateFutureBooking(booking);
      } else {
        app.deleteFutureBooking(booking.id);
        await app.addBooking(booking);
      }
    } else {
      if (isFuture) {
        app.addFutureBooking(booking);
      } else {
        await app.addBooking(booking);
      }
    }
    
    if (!mounted) return;
    Navigator.pop(context);
  }
}
