// import 'package:flutter/foundation.dart' show kIsWeb;
// import 'package:flutter/material.dart';
// import 'package:pos/services/payroll_services.dart';
// import 'package:pos/utils/secure_storage.dart';
// import 'package:webview_flutter/webview_flutter.dart';
// // ignore: avoid_web_libraries_in_flutter
// import 'dart:html' as html;
// import 'dart:ui_web' as ui;

// class PayrollSlipPage extends StatefulWidget {
//   final int payrollId;

//   const PayrollSlipPage({super.key, required this.payrollId});

//   @override
//   State<PayrollSlipPage> createState() => _PayrollSlipPageState();
// }

// class _PayrollSlipPageState extends State<PayrollSlipPage> {
//   final PayrollService _payrollService = PayrollService();
//   final SecureStorage storage = SecureStorage();

//   // For mobile
//   WebViewController? _controller;

//   // For both
//   bool _isLoading = true;
//   String? _error;
//   String? _slipUrl;
//   String? _authToken;

//   @override
//   void initState() {
//     super.initState();
//     _initialize();
//   }

//   Future<void> _initialize() async {
//     try {
//       final token = await storage.read(key: '_token');
//       final baseUrl = _payrollService.getSlipUrl(widget.payrollId);

//       setState(() {
//         _authToken = token;
//       });

//       if (kIsWeb) {
//         // WEB: Add token to URL as query parameter
//         final uri = Uri.parse(baseUrl);
//         final urlWithToken = uri.replace(
//           queryParameters: {...uri.queryParameters, 'token': token ?? ''},
//         );

//         setState(() {
//           _slipUrl = urlWithToken.toString();
//         });

//         // Register iframe for web
//         _registerIframe(urlWithToken.toString());

//         setState(() {
//           _isLoading = false;
//         });
//       } else {
//         // MOBILE: Use WebView with header
//         _initializeMobileWebView(baseUrl, token);
//       }
//     } catch (e) {
//       setState(() {
//         _isLoading = false;
//         _error = 'Error initializing: $e';
//       });
//     }
//   }

//   /// Register iframe untuk web
//   void _registerIframe(String url) {
//     if (!kIsWeb) return;

//     final viewId = 'slip-iframe-${widget.payrollId}';

//     // Check if already registered
//     // ignore: undefined_prefixed_name
//     try {
//       ui.platformViewRegistry.registerViewFactory(viewId, (int id) {
//         final iframe =
//             html.IFrameElement()
//               ..src = url
//               ..style.border = 'none'
//               ..style.width = '100%'
//               ..style.height = '100%'
//               ..allow = 'fullscreen';

//         // Handle load events
//         iframe.onLoad.listen((event) {
//           if (mounted) {
//             setState(() {
//               _isLoading = false;
//             });
//           }
//         });

//         iframe.onError.listen((event) {
//           if (mounted) {
//             setState(() {
//               _isLoading = false;
//               _error = 'Failed to load slip';
//             });
//           }
//         });

//         return iframe;
//       });
//     } catch (e) {
//       // Already registered, ignore
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   /// Initialize WebView untuk mobile
//   Future<void> _initializeMobileWebView(String url, String? token) async {
//     _controller =
//         WebViewController()
//           ..setJavaScriptMode(JavaScriptMode.unrestricted)
//           ..setNavigationDelegate(
//             NavigationDelegate(
//               onPageStarted: (String url) {
//                 if (mounted) {
//                   setState(() => _isLoading = true);
//                 }
//               },
//               onPageFinished: (String url) {
//                 if (mounted) {
//                   setState(() => _isLoading = false);
//                 }
//               },
//               onWebResourceError: (WebResourceError error) {
//                 if (mounted) {
//                   setState(() {
//                     _isLoading = false;
//                     _error = 'Failed to load slip: ${error.description}';
//                   });
//                 }
//               },
//             ),
//           )
//           ..loadRequest(
//             Uri.parse(url),
//             headers: token != null ? {'Authorization': 'Bearer $token'} : {},
//           );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Slip Gaji'),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh),
//             onPressed: () {
//               setState(() {
//                 _error = null;
//                 _isLoading = true;
//               });
//               _initialize();
//             },
//             tooltip: 'Refresh',
//           ),
//           IconButton(
//             icon: const Icon(Icons.download),
//             onPressed: _downloadSlip,
//             tooltip: 'Download PDF',
//           ),
//         ],
//       ),
//       body: _buildBody(),
//     );
//   }

//   Widget _buildBody() {
//     if (_isLoading) {
//       return _buildLoadingWidget();
//     }

//     if (_error != null) {
//       return _buildErrorWidget();
//     }

//     if (kIsWeb) {
//       return _buildWebView();
//     } else {
//       return _buildMobileView();
//     }
//   }

//   /// Web View (IFrame)
//   Widget _buildWebView() {
//     if (_slipUrl == null) {
//       return const Center(child: Text('Failed to load slip URL'));
//     }

//     final viewId = 'slip-iframe-${widget.payrollId}';

//     return HtmlElementView(viewType: viewId);
//   }

//   /// Mobile View (WebView)
//   Widget _buildMobileView() {
//     if (_controller == null) {
//       return const Center(child: Text('Failed to initialize viewer'));
//     }

//     return WebViewWidget(controller: _controller!);
//   }

//   /// Loading Widget
//   Widget _buildLoadingWidget() {
//     return Container(
//       color: Colors.white,
//       child: const Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             CircularProgressIndicator(),
//             SizedBox(height: 16),
//             Text('Loading slip gaji...'),
//           ],
//         ),
//       ),
//     );
//   }

//   /// Error Widget
//   Widget _buildErrorWidget() {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.all(32),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const Icon(Icons.error_outline, size: 64, color: Colors.red),
//             const SizedBox(height: 16),
//             Text(
//               _error!,
//               textAlign: TextAlign.center,
//               style: const TextStyle(color: Colors.red),
//             ),
//             const SizedBox(height: 24),
//             ElevatedButton.icon(
//               onPressed: () {
//                 setState(() {
//                   _error = null;
//                   _isLoading = true;
//                 });
//                 _initialize();
//               },
//               icon: const Icon(Icons.refresh),
//               label: const Text('Retry'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   /// Download Slip
//   Future<void> _downloadSlip() async {
//     try {
//       final downloadUrl = _payrollService.getSlipDownloadUrl(widget.payrollId);

//       if (kIsWeb) {
//         // WEB: Add token to URL and download
//         final uri = Uri.parse(downloadUrl);
//         final urlWithToken = uri.replace(
//           queryParameters: {...uri.queryParameters, 'token': _authToken ?? ''},
//         );

//         // Trigger download
//         html.AnchorElement(href: urlWithToken.toString())
//           ..setAttribute('download', 'slip-gaji-${widget.payrollId}.pdf')
//           ..setAttribute('target', '_blank')
//           ..click();

//         if (mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text('Download started...'),
//               backgroundColor: Colors.green,
//             ),
//           );
//         }
//       } else {
//         // MOBILE: Open in external browser
//         showDialog(
//           context: context,
//           builder:
//               (context) => AlertDialog(
//                 title: const Text('Download Slip'),
//                 content: const Text(
//                   'Slip akan dibuka di browser untuk didownload.',
//                 ),
//                 actions: [
//                   TextButton(
//                     onPressed: () => Navigator.pop(context),
//                     child: const Text('Batal'),
//                   ),
//                   ElevatedButton(
//                     onPressed: () {
//                       Navigator.pop(context);
//                       // TODO: Implement dengan url_launcher
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         const SnackBar(
//                           content: Text('Download functionality coming soon'),
//                         ),
//                       );
//                     },
//                     child: const Text('Download'),
//                   ),
//                 ],
//               ),
//         );
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Failed to download: $e'),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     }
//   }
// }
