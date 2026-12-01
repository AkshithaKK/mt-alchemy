import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../learning/course_pages.dart';
import '../store/store_pages.dart';
import '../../state/cart.dart';
import '../../widgets/ui.dart';
import 'site_widgets.dart';

// -------------------- LEARNING HUB --------------------

/// Entrance to the LMS (Scope 4.9).
class LearningPage extends StatelessWidget {
  final String? initialCategory;

  const LearningPage({super.key, this.initialCategory});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const PageBanner(
            image: 'assets/images/training.jpg',
            title: 'Learn. Apply. Grow.',
            subtitle:
                'Self-paced courses on emotional intelligence, leadership and well-being, '
                'each with a short assessment and a certificate when you pass.',
          ),
          const SizedBox(height: 30),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: CourseCatalogue(
              initialCategory: initialCategory,
              cardBuilder: (course, onTap) =>
                  CourseCard(course: course, onTap: onTap),
            ),
          ),
          const SizedBox(height: 30),
          CtaBand(
            title: 'Not sure which course to pick?',
            text:
                'Our free EQ self-assessment takes about five minutes and suggests courses '
                'based on your results.',
            button: 'Take the EQ self-assessment',
            onPressed: () => AppNav.go(context, 'EQ Assessment'),
          ),
          const SiteFooter(),
        ],
      ),
    );
  }
}

// -------------------- STORE --------------------

class StorePage extends StatelessWidget {
  final VoidCallback onCart;

  const StorePage({super.key, required this.onCart});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<Cart>();
    return SingleChildScrollView(
      child: Column(
        children: [
          const PageBanner(
            image: 'assets/images/resources.jpg',
            title: 'MT Alchemy Store',
            subtitle:
            'Digital downloads and physical learning tools for individuals and teams.',
          ),
          const SizedBox(height: 30),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: StoreCatalogue(),
          ),
          const SizedBox(height: 25),
          OutlinedButton.icon(
            onPressed: onCart,
            icon: const Icon(Icons.shopping_cart_outlined),
            label: Text('View Cart (${cart.count})'),
          ),
          const SizedBox(height: 45),
          const SiteFooter(),
        ],
      ),
    );
  }
}

// -------------------- CART --------------------

class CartPage extends StatelessWidget {
  final VoidCallback onShop;

  const CartPage({super.key, required this.onShop});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const PageBanner(
            title: 'Your Cart',
            subtitle: 'Review your items, then check out securely.',
          ),
          const SizedBox(height: 30),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: CartView(onShop: onShop),
            ),
          ),
          const SizedBox(height: 45),
          const SiteFooter(),
        ],
      ),
    );
  }
}
