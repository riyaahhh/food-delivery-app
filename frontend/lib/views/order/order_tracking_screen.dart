import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../viewmodels/order_viewmodel.dart';
import '../../data/models/order_model.dart';

class OrderTrackingScreen extends StatefulWidget {
  final int orderId;
  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  OrderModel? _order;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  Future<void> _loadOrder() async {
    final order = await context.read<OrderViewModel>().getOrderById(
      widget.orderId,
    );
    if (mounted)
      setState(() {
        _order = order;
        _loading = false;
      });
  }

  static const List<Map<String, dynamic>> _steps = [
    {
      'status': 'PLACED',
      'title': 'Order Placed',
      'subtitle': 'Your order has been received',
      'icon': Icons.receipt_long_outlined,
    },
    {
      'status': 'CONFIRMED',
      'title': 'Confirmed',
      'subtitle': 'Restaurant accepted your order',
      'icon': Icons.check_circle_outline,
    },
    {
      'status': 'PREPARING',
      'title': 'Preparing',
      'subtitle': 'Chef is cooking your food',
      'icon': Icons.restaurant_outlined,
    },
    {
      'status': 'OUT_FOR_DELIVERY',
      'title': 'On the Way',
      'subtitle': 'Rider is heading to you',
      'icon': Icons.delivery_dining_outlined,
    },
    {
      'status': 'DELIVERED',
      'title': 'Delivered',
      'subtitle': 'Enjoy your meal! 😋',
      'icon': Icons.home_outlined,
    },
  ];

  int get _currentStep {
    if (_order == null) return 0;
    final statuses = _steps.map((s) => s['status']).toList();
    return statuses.indexOf(_order!.status).clamp(0, _steps.length - 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Track Order'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () {
              Navigator.of(context).popUntil((r) => r.isFirst);
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _order == null
          ? const Center(child: Text('Order not found'))
          : RefreshIndicator(
              onRefresh: _loadOrder,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  // ─── Success Banner ─────────────────────────────
                  if (_order!.status == 'PLACED')
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.check_circle,
                            color: Colors.white,
                            size: 56,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Order Placed Successfully! 🎉',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Order #${_order!.orderNumber}',
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 24),

                  // ─── Tracking Steps ─────────────────────────────
                  const Text(
                    'Order Status',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  ...List.generate(_steps.length, (i) {
                    final step = _steps[i];
                    final isCompleted = i <= _currentStep;
                    final isCurrent = i == _currentStep;
                    final isCancelled = _order!.status == 'CANCELLED';

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isCancelled
                                    ? Colors.red.withOpacity(0.1)
                                    : isCompleted
                                    ? AppTheme.primaryColor
                                    : AppTheme.dividerColor,
                                boxShadow: isCurrent && !isCancelled
                                    ? [
                                        BoxShadow(
                                          color: AppTheme.primaryColor
                                              .withOpacity(0.3),
                                          blurRadius: 12,
                                          spreadRadius: 2,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Icon(
                                step['icon'] as IconData,
                                color: isCompleted && !isCancelled
                                    ? Colors.white
                                    : AppTheme.textSecondary,
                                size: 22,
                              ),
                            ),
                            if (i < _steps.length - 1)
                              Container(
                                width: 2,
                                height: 40,
                                color: isCompleted && i < _currentStep
                                    ? AppTheme.primaryColor
                                    : AppTheme.dividerColor,
                              ),
                          ],
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 10, bottom: 32),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  step['title'] as String,
                                  style: TextStyle(
                                    fontWeight: isCurrent
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                    color: isCompleted && !isCancelled
                                        ? AppTheme.primaryColor
                                        : AppTheme.textSecondary,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  step['subtitle'] as String,
                                  style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  }),

                  const SizedBox(height: 8),

                  // ─── Estimated Time ─────────────────────────────
                  if (_order!.isActive)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppTheme.primaryColor.withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.schedule,
                            color: AppTheme.primaryColor,
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Estimated Delivery',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                _order!.estimatedDelivery != null
                                    ? 'By ${_order!.estimatedDelivery!.substring(11, 16)}'
                                    : '30-45 minutes',
                                style: TextStyle(
                                  color: AppTheme.primaryColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 20),

                  // ─── Order Summary ──────────────────────────────
                  const Text(
                    'Order Summary',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceColor,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        ..._order!.orderItems.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Text(
                                  '${item.quantity}x',
                                  style: TextStyle(
                                    color: AppTheme.primaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(child: Text(item.name)),
                                Text(
                                  '₹${item.totalPrice.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Divider(),
                        Row(
                          children: [
                            const Text(
                              'Grand Total',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '₹${_order!.grandTotal.toStringAsFixed(0)}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
