import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/database_service.dart';
import '../../services/auth_service.dart';
import '../../models/app_models.dart';

class BagDetailsScreen extends StatefulWidget {
  final SurpriseBag bag;
  const BagDetailsScreen({super.key, required this.bag});

  @override
  State<BagDetailsScreen> createState() => _BagDetailsScreenState();
}

class _BagDetailsScreenState extends State<BagDetailsScreen> {
  final DatabaseService _db = DatabaseService();
  final AuthService _auth = AuthService();
  bool _isPurchasing = false;

  void _handlePurchase() async {
    final user = _auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must be logged in to purchase.')),
      );
      return;
    }

    setState(() => _isPurchasing = true);
    try {
      await _db.purchaseBag(
        widget.bag.id,
        user.uid,
        widget.bag.restaurantName,
        widget.bag.discountedPrice,
      );
      setState(() => _isPurchasing = false);

      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: Text('Purchase Successful!', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
          content: Text(
            'You secured a Surprise Bag from ${widget.bag.restaurantName}. Please pick it up between ${widget.bag.pickupStartTime} to ${widget.bag.pickupEndTime}.'
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // close dialog
                Navigator.pop(context); // close screen
              },
              child: const Text('OK', style: TextStyle(color: Color(0xFFD7582A))),
            )
          ],
        )
      );
    } catch (e) {
      setState(() => _isPurchasing = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Purchase failed: $e')),
      );
    }
  }

  void _openMap() async {
    final uri = Uri.parse('https://maps.google.com/?q=${Uri.encodeComponent(widget.bag.restaurantName)}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.bag.restaurantName, style: GoogleFonts.inter(color: Colors.white)),
        backgroundColor: const Color(0xFFD7582A),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Icon(
                        Icons.shopping_bag,
                        size: 80,
                        color: const Color(0xFFD7582A).withValues(alpha: 0.8),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      widget.bag.title,
                      style: GoogleFonts.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF0D3B2E),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'This surprise bag contains surplus food from today. By picking this up at a discount, you help prevent food waste!',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        color: Colors.grey[700],
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 32),
                    _buildInfoRow(Icons.access_time, 'Pickup Time', '${widget.bag.pickupStartTime} - ${widget.bag.pickupEndTime}'),
                    const SizedBox(height: 16),
                    _buildInfoRow(Icons.location_on_outlined, 'Location', 'Tap to open map', onTap: _openMap),
                    const SizedBox(height: 16),
                    _buildInfoRow(Icons.local_offer_outlined, 'Value', 'Originally ₹${widget.bag.originalPrice}', isStrikethrough: true),
                  ],
                ),
              ),
            ),
            // Bottom Action Bar
            Container(
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Total Price',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        '₹${widget.bag.discountedPrice}',
                        style: GoogleFonts.inter(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF0D3B2E),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: SizedBox(
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isPurchasing ? null : _handlePurchase,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD7582A),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                          elevation: 0,
                        ),
                        child: _isPurchasing 
                           ? const CircularProgressIndicator(color: Colors.white)
                           : Text(
                          'Buy Now',
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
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

  Widget _buildInfoRow(IconData icon, String title, String subtitle, {bool isStrikethrough = false, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFFD7582A), size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    color: onTap != null ? Colors.blue[700] : Colors.black87,
                    decoration: isStrikethrough ? TextDecoration.lineThrough : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
