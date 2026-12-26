import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_kit/flutter_kit.dart';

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
  String _imagePath = "";
  int _cntScanned = 0;
  int _cntUploaded = 0;

  // lists

  // controllers, listeners and focus nodes
  final TextEditingController _barcodeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  initState() {
    super.initState();

    refresh();
  }

  @override
  dispose() {
    // clear all lists and maps

    // dispose all controllers and focus nodes
    _barcodeController.dispose();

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
    return JWidgets().createTopLevelCard(
      context: context,
      title: "Dashboard",
      child: Align(
        alignment: AlignmentGeometry.centerLeft,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text("Scanned products:")),
                  Expanded(child: Text(_cntScanned.toString())),
                ],
              ),

              Row(
                children: [
                  Expanded(child: Text("Uploaded products:")),
                  Expanded(child: Text(_cntUploaded.toString())),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _createProductTile(BuildContext context) {
    return JWidgets().createTopLevelCard(
      context: context,
      title: "Scanned product",
      child: Column(
        children: [
          // barcode scanner
          Row(
            children: [
              Text("Barcode"),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  controller: _barcodeController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please scan a barcode';
                    }
                    return null;
                  },
                ),
              ),
              Column(
                children: [
                  IconButton(
                    onPressed: () =>
                        JWidgets().showBarcodeScanner(context, (String value) {
                          setState(() {
                            _barcodeController.text = value;
                          });
                        }),
                    icon: Icon(CupertinoIcons.barcode_viewfinder),
                  ),
                ],
              ),
            ],
          ),

          // captured image
          const SizedBox(height: 8),
          InkWell(
            onTap: () async {
              String path =
                  await JWidgets().showCamera(square: true, lowres: true) ?? "";

              if (!context.mounted) return;
              setState(() {
                if (path.isNotEmpty) {
                  // try {
                  //   File(_imagePath).delete();
                  // } catch (e) {
                  //   // ignore
                  // }
                  Utils().tryExecute(() => File(_imagePath).delete());

                  _imagePath = path;
                }
              });
            },
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(
                  color: Theme.of(context).primaryColor,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: _imagePath.isEmpty
                  ? const Center(child: Icon(Icons.camera_alt))
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(
                        File(_imagePath),
                        fit: BoxFit.cover,
                        cacheWidth: 250,
                        cacheHeight: 250,
                      ),
                    ),
            ),
          ),

          // buttons
          const SizedBox(height: 8),
          Row(
            children: [
              // cancel button
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    _formKey.currentState?.reset();

                    setState(() {
                      if (_imagePath.isNotEmpty) {
                        Utils().tryExecute(() => File(_imagePath).delete());
                        _imagePath = "";
                      }

                      _barcodeController.clear();
                    });
                  },
                  child: Text("Reset"),
                ),
              ),

              // save button
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _onSave(context),
                  child: Text("Save"),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _onSave(BuildContext context) async {
    if (_formKey.currentState?.validate() != true) {
      return;
    }

    if (_imagePath.isEmpty) {
      Toaster().error("Please take a picture of the product");
      return;
    }

    await _queueUpload(_imagePath);

    setState(() {
      _imagePath = "";
      _barcodeController.clear();
      _cntScanned++;
    });
  }

  Future<void> _processUploadQueue() async {
    // TODO: mutex lock

    final queueRaw = await LS().read("UploadQueue");

    if (queueRaw != null) {
      List<dynamic> queue = jsonDecode(queueRaw);

      for (var itemRaw in queue) {
        Map<String, dynamic> itemJson = Map<String, dynamic>.from(itemRaw);
        String fileToUpload = itemJson['file_path'];

        final ext = '.${fileToUpload.split('.').last}';
        String newFilename = "${itemJson['barcode']}$ext";

        await Utils().uploadFileToDrive(
          fileToUpload,
          newFilename,
          deleteFile: true,
        );
      }
    }
  }

  Future<void> _queueUpload(String path) async {
    // add to queue
    final Map<String, dynamic> json = {
      "file_path": path,
      "barcode": _barcodeController.text,
    };
    final str = await LS().read("UploadQueue");

    final List<Map<String, dynamic>> list = [];
    if (str != null && str.isNotEmpty) {
      final List<dynamic> ret = jsonDecode(str);
      list.addAll(ret.map((e) => Map<String, dynamic>.from(e as Map)));
    }
    list.add(json);

    await LS().write("UploadQueue", jsonEncode(list));

    // process queue
    _processUploadQueue();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ResponsiveScaffold(
          // title
          title: widget.title,

          // toolbar icons
          // toolbarActions: [ResponsiveToolbarAction(icon: Icon(Icons.refresh))],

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
                      const SizedBox(height: 10),

                      _createDashboard(context),
                      Form(key: _formKey, child: _createProductTile(context)),

                      // leave some space at bottom
                      const SizedBox(height: 100),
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
