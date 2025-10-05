// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';
import 'cart_screen.dart';
import 'add_product_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<ProductProvider>(context, listen: false).fetchProducts();
      Provider.of<CartProvider>(context, listen: false).fetchCart();
    });
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Grocery Store'),
        leading: IconButton(
          icon: const Icon(Icons.logout_outlined),
          onPressed: () {
            Provider.of<AuthProvider>(context, listen: false).logout();
          },
        ),
        actions: [
          Consumer<CartProvider>(
            builder: (_, cart, ch) => Badge(
              label: Text(cart.itemCount.toString()),
              isLabelVisible: cart.itemCount > 0,
              child: ch,
            ),
            child: IconButton(
              icon: const Icon(Icons.shopping_cart_outlined),
              onPressed: () {
                Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (ctx) => const CartScreen()));
              },
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (ctx) => const AddProductScreen()));
        },
        child: const Icon(Icons.add),
        tooltip: 'Add Product',
      ),
      body: productProvider.products.isEmpty
          ? const Center(child: Text('No products found. Add one!'))
          : GridView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: productProvider.products.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.8,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemBuilder: (ctx, i) {
                final product = productProvider.products[i];
                return ProductGridItem(product: product);
              },
            ),
    );
  }
}

// A new widget for the grid item to keep the build method clean
class ProductGridItem extends StatelessWidget {
  const ProductGridItem({super.key, required this.product});

  final dynamic product;

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: GridTile(
        footer: GridTileBar(
          backgroundColor: Colors.black54,
          title: Text(
            product.name,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            '\$${product.price.toStringAsFixed(2)}',
            style: const TextStyle(fontSize: 12),
          ),
          trailing: IconButton(
            icon: const Icon(Icons.add_shopping_cart),
            onPressed: () {
              cartProvider.addItem(product.id);
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${product.name} added to cart!'),
                  duration: const Duration(seconds: 2),
                  backgroundColor: Theme.of(context).colorScheme.secondary,
                ),
              );
            },
            color: Theme.of(context).colorScheme.secondary,
          ),
        ),
        child: FadeInImage(
          placeholder: const AssetImage(
            'assets/images/placeholder.png',
          ), // Add a placeholder image
          image: NetworkImage(product.imageUrl),
          fit: BoxFit.cover,
          imageErrorBuilder: (context, error, stackTrace) {
            return const Center(
              child: Icon(Icons.image_not_supported, color: Colors.grey),
            );
          },
        ),
      ),
    );
  }
}
