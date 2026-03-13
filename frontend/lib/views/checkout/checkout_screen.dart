import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../viewmodels/cart_viewmodel.dart';
import '../../viewmodels/order_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../../data/models/order_model.dart';
import '../order/order_tracking_screen.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../../core/services/api_service.dart';
import '../../core/constants/app_constants.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  AddressModel? _selectedAddress;
  String _paymentMethod = 'CASH_ON_DELIVERY';
  late Razorpay _razorpay;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _onPaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _onPaymentError);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<ProfileViewModel>().loadProfile();
      final addresses = context.read<ProfileViewModel>().addresses;
      if (addresses.isNotEmpty) {
        setState(() {
          _selectedAddress = addresses.firstWhere(
            (a) => a.isDefault,
            orElse: () => addresses.first,
          );
        });
      }
    });
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (_selectedAddress == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a delivery address')),
      );
      return;
    }

    final orderVm = context.read<OrderViewModel>();
    final cartVm = context.read<CartViewModel>();

    final order = await orderVm.placeOrder(
      deliveryAddressId: _selectedAddress!.id!,
      paymentMethod: _paymentMethod,
      couponCode: cartVm.appliedCoupon,
    );

    if (!mounted) return;

    if (order == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(orderVm.errorMessage ?? 'Order failed'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    if (_paymentMethod == 'RAZORPAY') {
      await _openRazorpay(order);
    } else {
      // COD - go to order confirmation
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => OrderTrackingScreen(orderId: order.id),
        ),
        (route) => route.isFirst,
      );
    }
  }

  Future<void> _openRazorpay(OrderModel order) async {
    try {
      final data = await ApiService.post(
        '${AppConstants.createRazorpayOrder}?orderId=${order.id}',
        {},
      );

      var options = {
        'key': data['razorpay_key_id'],
        'amount': data['amount'],
        'currency': 'INR',
        'name': 'FoodRush',
        'description': 'Order #${order.orderNumber}',
        'order_id': data['razorpay_order_id'],
        'prefill': {'contact': '9999999999', 'email': 'user@foodrush.com'},
        'theme': {'color': '#FF6B35'},
      };
      _razorpay.open(options);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment error: $e'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  void _onPaymentSuccess(PaymentSuccessResponse response) async {
    // Verify on backend
    await ApiService.post(AppConstants.verifyPayment, {
      'razorpay_order_id': response.orderId,
      'razorpay_payment_id': response.paymentId,
      'razorpay_signature': response.signature,
    });

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => OrderTrackingScreen(
          orderId: context.read<OrderViewModel>().currentOrder!.id,
        ),
      ),
      (route) => route.isFirst,
    );
  }

  void _onPaymentError(PaymentFailureResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Payment failed: ${response.message}'),
        backgroundColor: AppTheme.errorColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartViewModel>();
    final profile = context.watch<ProfileViewModel>();
    final order = context.watch<OrderViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ─── Delivery Address ─────────────────────────────────
          _SectionTitle(title: '📍 Delivery Address'),
          if (profile.addresses.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.dividerColor),
              ),
              child: Column(
                children: [
                  const Text(
                    'No addresses saved',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: () {
                      /* Add address flow */
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Add Address'),
                  ),
                ],
              ),
            )
          else
            ...profile.addresses.map(
              (address) => RadioListTile<AddressModel>(
                value: address,
                groupValue: _selectedAddress,
                activeColor: AppTheme.primaryColor,
                onChanged: (v) => setState(() => _selectedAddress = v),
                title: Text(
                  address.label,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(address.fullAddress),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                tileColor: AppTheme.surfaceColor,
              ),
            ),

          const SizedBox(height: 20),

          // ─── Payment Method ──────────────────────────────────
          _SectionTitle(title: '💳 Payment Method'),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                RadioListTile<String>(
                  value: 'CASH_ON_DELIVERY',
                  groupValue: _paymentMethod,
                  activeColor: AppTheme.primaryColor,
                  onChanged: (v) => setState(() => _paymentMethod = v!),
                  title: const Text(
                    'Cash on Delivery',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  secondary: const Icon(
                    Icons.money,
                    color: AppTheme.successColor,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                RadioListTile<String>(
                  value: 'RAZORPAY',
                  groupValue: _paymentMethod,
                  activeColor: AppTheme.primaryColor,
                  onChanged: (v) => setState(() => _paymentMethod = v!),
                  title: const Text(
                    'Razorpay',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text('Pay with UPI, Card, Net Banking'),
                  secondary: const Icon(
                    Icons.payment,
                    color: AppTheme.primaryColor,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ─── Price Summary ────────────────────────────────────
          _SectionTitle(title: '🧾 Bill Summary'),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                _PriceRow('Subtotal', '₹${cart.subtotal.toStringAsFixed(0)}'),
                const SizedBox(height: 6),
                _PriceRow('GST (5%)', '₹${cart.gstAmount.toStringAsFixed(0)}'),
                const SizedBox(height: 6),
                _PriceRow(
                  'Delivery',
                  '₹${cart.deliveryCharge.toStringAsFixed(0)}',
                ),
                if (cart.appliedCoupon != null) ...[
                  const SizedBox(height: 6),
                  _PriceRow(
                    'Coupon (${cart.appliedCoupon})',
                    '-₹${cart.discountAmount.toStringAsFixed(0)}',
                    color: AppTheme.successColor,
                  ),
                ],
                const Divider(height: 16),
                Row(
                  children: [
                    const Text(
                      'Total to Pay',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '₹${cart.grandTotal.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 100),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16).copyWith(bottom: 24),
        child: SizedBox(
          height: 56,
          child: ElevatedButton(
            onPressed: order.isLoading ? null : _placeOrder,
            child: order.isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : Text(
                    _paymentMethod == 'RAZORPAY'
                        ? 'Pay ₹${cart.grandTotal.toStringAsFixed(0)}'
                        : 'Place Order (COD)',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  const _PriceRow(this.label, this.value, {this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: const TextStyle(color: AppTheme.textSecondary)),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: color ?? AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }
}
