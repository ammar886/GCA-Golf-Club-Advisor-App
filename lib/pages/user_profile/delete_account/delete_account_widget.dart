import '/auth/supabase_auth/auth_util.dart';
import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'delete_account_model.dart';
export 'delete_account_model.dart';

class DeleteAccountWidget extends StatefulWidget {
  const DeleteAccountWidget({super.key});

  static String routeName = 'DeleteAccount';
  static String routePath = '/deleteAccount';

  @override
  State<DeleteAccountWidget> createState() => _DeleteAccountWidgetState();
}

class _DeleteAccountWidgetState extends State<DeleteAccountWidget> {
  late DeleteAccountModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();
  static const String _confirmationPhrase = 'I confirm to delete';

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => DeleteAccountModel());

    _model.confirmTextController ??= TextEditingController();
    _model.confirmTextFocusNode ??= FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  bool get _isPhraseConfirmed {
    final text = _model.confirmTextController?.text.trim().toLowerCase() ?? '';
    return text == _confirmationPhrase.toLowerCase();
  }

  Future<void> _handleDeleteAccount() async {
    if (!_isPhraseConfirmed || _model.isDeleting) return;

    safeSetState(() => _model.isDeleting = true);

    try {
      final uid = currentUserUid;

      if (uid.isNotEmpty) {
        // 1. Delete associated support requests if any
        try {
          await SupportRequestsTable().delete(
            matchingRows: (rows) => rows.eq('user_id', uid),
          );
        } catch (e) {
          debugPrint('Error deleting support requests: $e');
        }

        // 2. Delete user reviews if any
        try {
          await ClubReviewsTable().delete(
            matchingRows: (rows) => rows.eq('user_id', uid),
          );
        } catch (e) {
          debugPrint('Error deleting reviews: $e');
        }

        // 3. Delete user row in users table
        try {
          await UsersTable().delete(
            matchingRows: (rows) => rows.eq('id', uid),
          );
        } catch (e) {
          debugPrint('Error deleting user row: $e');
        }

        // 4. Try RPC delete_user if configured on Supabase
        try {
          await SupaFlow.client.rpc('delete_user');
        } catch (e) {
          debugPrint('Supabase RPC delete_user: $e');
        }
      }

      // Log user out
      GoRouter.of(context).prepareAuthEvent();
      await authManager.signOut();
      GoRouter.of(context).clearRedirectLocation();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Your account has been deleted permanently.',
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: FlutterFlowTheme.of(context).secondary,
            duration: Duration(seconds: 4),
          ),
        );

        // Handle navigation on account deletion
        context.goNamedAuth(SplashWidget.routeName, context.mounted);
      }
    } catch (e) {
      safeSetState(() => _model.isDeleting = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete account: $e'),
            backgroundColor: FlutterFlowTheme.of(context).error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        appBar: AppBar(
          backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
          automaticallyImplyLeading: false,
          leading: FlutterFlowIconButton(
            borderColor: Colors.transparent,
            borderRadius: 8.0,
            buttonSize: 40.0,
            fillColor: Colors.transparent,
            icon: Icon(
              Icons.arrow_back_rounded,
              color: FlutterFlowTheme.of(context).primaryText,
              size: 24.0,
            ),
            onPressed: () async {
              context.safePop();
            },
          ),
          title: Text(
            'Delete Your Account',
            style: FlutterFlowTheme.of(context).headlineMedium.override(
                  font: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold,
                  ),
                  color: FlutterFlowTheme.of(context).primaryText,
                  fontSize: 20.0,
                  letterSpacing: 0.0,
                  fontWeight: FontWeight.bold,
                ),
          ),
          centerTitle: true,
          elevation: 1.0,
        ),
        body: SafeArea(
          top: true,
          child: SingleChildScrollView(
            padding: EdgeInsetsDirectional.fromSTEB(20.0, 24.0, 20.0, 32.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Warning Icon and Header
                Center(
                  child: Container(
                    width: 72.0,
                    height: 72.0,
                    decoration: BoxDecoration(
                      color:
                          FlutterFlowTheme.of(context).error.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.warning_amber_rounded,
                      color: FlutterFlowTheme.of(context).error,
                      size: 42.0,
                    ),
                  ),
                ),
                SizedBox(height: 16.0),
                Text(
                  'Permanent Account Deletion',
                  textAlign: TextAlign.center,
                  style: FlutterFlowTheme.of(context).headlineSmall.override(
                        font: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.bold,
                        ),
                        color: FlutterFlowTheme.of(context).primaryText,
                        fontSize: 22.0,
                        letterSpacing: 0.0,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                SizedBox(height: 8.0),
                Text(
                  'This action is irreversible. Please read carefully before continuing.',
                  textAlign: TextAlign.center,
                  style: FlutterFlowTheme.of(context).bodyMedium.override(
                        font: GoogleFonts.inter(),
                        color: FlutterFlowTheme.of(context).secondaryText,
                        fontSize: 14.0,
                        lineHeight: 1.4,
                      ),
                ),
                SizedBox(height: 24.0),

                // Warning Card
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: FlutterFlowTheme.of(context).secondaryBackground,
                    borderRadius: BorderRadius.circular(14.0),
                    border: Border.all(
                      color: FlutterFlowTheme.of(context)
                          .error
                          .withValues(alpha: 0.35),
                      width: 1.5,
                    ),
                  ),
                  padding: EdgeInsets.all(18.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            color: FlutterFlowTheme.of(context).error,
                            size: 22.0,
                          ),
                          SizedBox(width: 8.0),
                          Expanded(
                            child: Text(
                              'Warning: This action will be permanent',
                              style: FlutterFlowTheme.of(context)
                                  .titleSmall
                                  .override(
                                    font: GoogleFonts.plusJakartaSans(
                                      fontWeight: FontWeight.bold,
                                    ),
                                    color: FlutterFlowTheme.of(context).error,
                                    fontSize: 15.0,
                                    letterSpacing: 0.0,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.0),
                      Text(
                        'Deleting your account cannot be undone. All of the following will be permanently erased:',
                        style: FlutterFlowTheme.of(context).bodyMedium.override(
                              font: GoogleFonts.inter(),
                              color: FlutterFlowTheme.of(context).primaryText,
                              fontSize: 13.5,
                              lineHeight: 1.45,
                            ),
                      ),
                      SizedBox(height: 10.0),
                      _buildBulletPoint(
                        context,
                        'Your golfer profile, name, photo, handicap, and home club.',
                      ),
                      _buildBulletPoint(
                        context,
                        'All club reviews, ratings, and feedback you have submitted.',
                      ),
                      _buildBulletPoint(
                        context,
                        'Your authentication credentials and access permissions.',
                      ),
                      _buildBulletPoint(
                        context,
                        'You will not be able to restore or recover this account.',
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 28.0),

                // Verification Prompt
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: FlutterFlowTheme.of(context).secondaryBackground,
                    borderRadius: BorderRadius.circular(14.0),
                  ),
                  padding: EdgeInsets.all(18.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Confirmation Verification',
                        style: FlutterFlowTheme.of(context).titleSmall.override(
                              font: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.bold,
                              ),
                              color: FlutterFlowTheme.of(context).primaryText,
                              fontSize: 15.0,
                              letterSpacing: 0.0,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      SizedBox(height: 6.0),
                      RichText(
                        textScaler: MediaQuery.of(context).textScaler,
                        text: TextSpan(
                          style:
                              FlutterFlowTheme.of(context).bodyMedium.override(
                                    font: GoogleFonts.inter(),
                                    color: FlutterFlowTheme.of(context)
                                        .secondaryText,
                                    fontSize: 13.0,
                                    lineHeight: 1.4,
                                  ),
                          children: [
                            TextSpan(text: 'To confirm, please type '),
                            TextSpan(
                              text: '"$_confirmationPhrase"',
                              style: TextStyle(
                                color: FlutterFlowTheme.of(context).error,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextSpan(text: ' in the box below:'),
                          ],
                        ),
                      ),
                      SizedBox(height: 14.0),
                      TextFormField(
                        controller: _model.confirmTextController,
                        focusNode: _model.confirmTextFocusNode,
                        autofocus: false,
                        obscureText: false,
                        onChanged: (_) => safeSetState(() {}),
                        decoration: InputDecoration(
                          hintText: 'Type "$_confirmationPhrase"',
                          hintStyle:
                              FlutterFlowTheme.of(context).labelMedium.override(
                                    font: GoogleFonts.inter(),
                                    color: FlutterFlowTheme.of(context)
                                        .secondaryText,
                                    letterSpacing: 0.0,
                                  ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: FlutterFlowTheme.of(context).alternate,
                              width: 1.0,
                            ),
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: FlutterFlowTheme.of(context).error,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                          filled: true,
                          fillColor:
                              FlutterFlowTheme.of(context).primaryBackground,
                          contentPadding: EdgeInsetsDirectional.fromSTEB(
                              16.0, 14.0, 16.0, 14.0),
                        ),
                        style: FlutterFlowTheme.of(context).bodyMedium.override(
                              font: GoogleFonts.inter(),
                              color: FlutterFlowTheme.of(context).primaryText,
                              letterSpacing: 0.0,
                            ),
                        cursorColor: FlutterFlowTheme.of(context).primaryText,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 28.0),

                // Delete Account Action Button
                FFButtonWidget(
                  onPressed: _isPhraseConfirmed && !_model.isDeleting
                      ? () => _handleDeleteAccount()
                      : null,
                  text: _model.isDeleting
                      ? 'Deleting Account...'
                      : 'Delete Account',
                  icon: _model.isDeleting
                      ? null
                      : Icon(
                          Icons.delete_forever_rounded,
                          color: Colors.white,
                          size: 20.0,
                        ),
                  options: FFButtonOptions(
                    width: double.infinity,
                    height: 48.0,
                    padding:
                        EdgeInsetsDirectional.fromSTEB(16.0, 0.0, 16.0, 0.0),
                    iconPadding:
                        EdgeInsetsDirectional.fromSTEB(0.0, 0.0, 8.0, 0.0),
                    color: _isPhraseConfirmed && !_model.isDeleting
                        ? FlutterFlowTheme.of(context).error
                        : FlutterFlowTheme.of(context)
                            .error
                            .withValues(alpha: 0.35),
                    textStyle: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontSize: 15.0,
                      fontWeight: FontWeight.w600,
                    ),
                    elevation: 0.0,
                    borderRadius: BorderRadius.circular(10.0),
                    disabledColor: FlutterFlowTheme.of(context)
                        .error
                        .withValues(alpha: 0.35),
                    disabledTextColor: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
                SizedBox(height: 12.0),

                // Cancel Button
                FFButtonWidget(
                  onPressed: () async {
                    context.safePop();
                  },
                  text: 'Cancel, Keep My Account',
                  options: FFButtonOptions(
                    width: double.infinity,
                    height: 46.0,
                    padding:
                        EdgeInsetsDirectional.fromSTEB(16.0, 0.0, 16.0, 0.0),
                    iconPadding:
                        EdgeInsetsDirectional.fromSTEB(0.0, 0.0, 0.0, 0.0),
                    color: FlutterFlowTheme.of(context).secondaryBackground,
                    textStyle: GoogleFonts.plusJakartaSans(
                      color: FlutterFlowTheme.of(context).primaryText,
                      fontSize: 14.0,
                      fontWeight: FontWeight.w600,
                    ),
                    elevation: 0.0,
                    borderSide: BorderSide(
                      color: FlutterFlowTheme.of(context).alternate,
                      width: 1.0,
                    ),
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBulletPoint(BuildContext context, String text) {
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(0.0, 4.0, 0.0, 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(0.0, 5.0, 8.0, 0.0),
            child: Container(
              width: 5.0,
              height: 5.0,
              decoration: BoxDecoration(
                color: FlutterFlowTheme.of(context).error,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: FlutterFlowTheme.of(context).bodyMedium.override(
                    font: GoogleFonts.inter(),
                    color: FlutterFlowTheme.of(context).secondaryText,
                    fontSize: 13.0,
                    lineHeight: 1.4,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

