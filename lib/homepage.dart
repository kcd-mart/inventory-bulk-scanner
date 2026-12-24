import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutterkit/flutterkit.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class HomePage extends StatefulWidget {
  final String title;
  final String? splashImage;

  const HomePage({super.key, required this.title, this.splashImage});

  @override
  // ignore: library_private_types_in_public_api
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // scalars
  bool _isLoading = true;

  // lists

  // controllers, listeners and focus nodes

  @override
  initState() {
    super.initState();

    refresh();
  }

  @override
  dispose() {
    // clear all lists and maps

    // dispose all controllers and focus nodes

    // listeners

    super.dispose();
  }

  Future<void> refresh() async {
    setState(() {
      _isLoading = true;
    });

    setState(() {
      _isLoading = false;
    });
  }

  Widget _createDashboard(BuildContext context) {
    return Widgets().createTopLevelCard(
      context: context,
      title: "Dashboard",
      child: Align(
        alignment: AlignmentGeometry.centerLeft,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Products scanned: 10"),
              Text("Local products: 6"),
              Text("Uploaded products: 4"),
            ],
          ),
        ),
      ),
    );
  }

  Widget _createScanner(BuildContext context) {
    return Widgets().createTopLevelCard(
      context: context,
      title: "Scanned product",
      child: Column(
        children: [
          // barcode scanner
          Row(
            children: [
              Text("Barcode"),
              SizedBox(width: 8),
              Expanded(child: TextField()),
              IconButton(
                onPressed: () {
                  showDialog<bool>(
                    context: context,
                    barrierDismissible:
                        false, // Prevents closing by tapping outside
                    builder: (BuildContext dialogContext) {
                      return AlertDialog(
                        content: Container(
                          width: 150,
                          height: 100,
                          decoration: BoxDecoration(
                            color: Colors.blue.shade100,
                            border: Border.all(color: Colors.blue, width: 2),
                          ),
                          child: Center(
                            child: MobileScanner(
                              onDetect: (BarcodeCapture barcodeCapture) {
                                print(barcodeCapture.raw);
                              },
                            ),
                          ),
                        ),
                        actions: [
                          OutlinedButton(
                            onPressed: () =>
                                Navigator.of(dialogContext).pop(false),
                            child: Text("Cancel"),
                          ),
                          ElevatedButton(
                            onPressed: () =>
                                Navigator.of(dialogContext).pop(true),
                            child: Text("Capture"),
                          ),
                        ],
                      );
                    },
                  );
                },
                icon: Icon(CupertinoIcons.barcode_viewfinder),
              ),
            ],
          ),

          // captured image
          SizedBox(height: 8),
          Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              border: Border.all(
                color: Theme.of(context).primaryColor,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(child: Icon(Icons.camera_alt)),
          ),

          // buttons
          SizedBox(height: 8),
          Row(
            children: [
              OutlinedButton(onPressed: () {}, child: Text("Cancel")),
              SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(onPressed: () {}, child: Text("Save")),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ResponsiveScaffold(
          // title
          title: widget.title,

          // toolbar icons
          toolbarActions: [
            // ResponsiveToolbarAction(
            //   icon: Icon(Icons.refresh),
            // ),
          ],

          // body
          body: RefreshIndicator(
            onRefresh: refresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Center(
                  child: Column(
                    children: [
                      // leave some space at top
                      SizedBox(height: 10),

                      _createDashboard(context),
                      _createScanner(context),

                      // leave some space at bottom
                      SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),

        // circular progress indicator
        if (_isLoading) LoadingOverlay(image: widget.splashImage),
      ],
    );
  }
}
