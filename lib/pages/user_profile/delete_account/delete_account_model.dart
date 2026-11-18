import '/flutter_flow/flutter_flow_util.dart';
import 'delete_account_widget.dart' show DeleteAccountWidget;
import 'package:flutter/material.dart';

class DeleteAccountModel extends FlutterFlowModel<DeleteAccountWidget> {
  /// State fields for stateful widgets in this page.
  FocusNode? confirmTextFocusNode;
  TextEditingController? confirmTextController;
  bool isDeleting = false;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    confirmTextFocusNode?.dispose();
    confirmTextController?.dispose();
  }
}

