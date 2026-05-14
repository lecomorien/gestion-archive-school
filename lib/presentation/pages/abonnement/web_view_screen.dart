import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebViewScreen extends StatefulWidget {
  final String url;

  const WebViewScreen({required this.url, super.key});

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    // Initialize WebViewController
    _controller =
        WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setNavigationDelegate(
            NavigationDelegate(
              onNavigationRequest: (NavigationRequest request) {
                if (request.url.startsWith('schoollifetrack://success')) {
                  Navigator.pop(context);
                  // Handle success (update UI or notify parent widget)
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Subscription successful!')),
                  );
                  return NavigationDecision.prevent;
                } else if (request.url.startsWith('schoollifetrack://cancel')) {
                  Navigator.pop(context);
                  // Handle cancel
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Subscription cancelled')),
                  );
                  return NavigationDecision.prevent;
                }
                return NavigationDecision.navigate;
              },
            ),
          )
          ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Stripe Checkout')),
      body: WebViewWidget(controller: _controller),
    );
  }
}