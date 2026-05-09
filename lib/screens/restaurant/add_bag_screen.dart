import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/database_service.dart';
import '../../services/auth_service.dart';
import '../../models/app_models.dart';

class AddBagScreen extends StatefulWidget {
  const AddBagScreen({super.key});

  @override
  State<AddBagScreen> createState() => _AddBagScreenState();
}

class _AddBagScreenState extends State<AddBagScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _qtyController = TextEditingController();
  final _priceController = TextEditingController();
  final _discountController = TextEditingController();
  final _startTimeController = TextEditingController();
  final _endTimeController = TextEditingController();

  final DatabaseService _db = DatabaseService();
  final AuthService _auth = AuthService();
  bool _isLoading = false;

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        final user = _auth.currentUser;
        if (user == null) throw Exception('Not logged in');

        final bag = SurpriseBag(
          id: '', // Firestore will auto-generate
          restaurantId: user.uid,
          restaurantName: user.displayName ?? 'Restaurant',
          title: _titleController.text.trim(),
          originalPrice: double.parse(_priceController.text.trim()),
          discountedPrice: double.parse(_discountController.text.trim()),
          quantity: int.parse(_qtyController.text.trim()),
          pickupStartTime: _startTimeController.text.trim(),
          pickupEndTime: _endTimeController.text.trim(),
        );

        await _db.addSurpriseBag(bag);

        setState(() => _isLoading = false);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Surprise Bag Listed Successfully!')),
        );
        Navigator.pop(context);
      } catch (e) {
        setState(() => _isLoading = false);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error listing bag: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _qtyController.dispose();
    _priceController.dispose();
    _discountController.dispose();
    _startTimeController.dispose();
    _endTimeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('List a Surprise Bag', style: GoogleFonts.inter(color: Colors.white)),
        backgroundColor: const Color(0xFFD7582A),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24.0),
            children: [
              Text(
                'Help rescue surplus food by offering it to customers nearby at a discount.',
                style: GoogleFonts.inter(fontSize: 16, color: Colors.grey[700]),
              ),
              const SizedBox(height: 32),
              _buildTextField('Bag Name/Title', _titleController, 'e.g. Vegetarian Dinner', TextInputType.text),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildTextField('Quantity', _qtyController, 'e.g. 5', TextInputType.number)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildTextField('Original Price (₹)', _priceController, 'e.g. 500', TextInputType.number)),
                ],
              ),
              const SizedBox(height: 16),
              _buildTextField('Discounted Price (₹)', _discountController, 'e.g. 150', TextInputType.number),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildTextField('Pickup Start', _startTimeController, '21:00', TextInputType.text)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildTextField('Pickup End', _endTimeController, '22:00', TextInputType.text)),
                ],
              ),
              const SizedBox(height: 48),
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD7582A),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                    'List Bag Now',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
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

  Widget _buildTextField(String label, TextEditingController controller, String hint, TextInputType type) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: type,
          validator: (value) => value == null || value.isEmpty ? 'Required' : null,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFD7582A)),
            ),
          ),
        ),
      ],
    );
  }
}
