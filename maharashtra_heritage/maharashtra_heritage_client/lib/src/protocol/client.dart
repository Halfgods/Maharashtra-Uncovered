/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'dart:typed_data' as _idt;
import 'package:http/http.dart' as _i85jenna;
import 'package:maharashtra_heritage_client/src/protocol/greetings/greeting.dart'
    as _io9zq8y1;
import 'package:maharashtra_heritage_client/src/protocol/heritage/contribution.dart'
    as _iyx8lrnw;
import 'package:maharashtra_heritage_client/src/protocol/heritage/contribution_result.dart'
    as _i3h9ee3l;
import 'package:maharashtra_heritage_client/src/protocol/heritage/fact_result.dart'
    as _ikm2pfvi;
import 'package:maharashtra_heritage_client/src/protocol/heritage/heritage_site.dart'
    as _ivck3tm6;
import 'package:maharashtra_heritage_client/src/protocol/heritage/story_result.dart'
    as _iecnzmbf;
import 'package:maharashtra_heritage_client/src/protocol/heritage/view3d_result.dart'
    as _i8mjxfir;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'protocol.dart' as _il2as5qe;

/// By extending [EmailOtpIdpBaseEndpoint], the email identity provider
/// endpoints, including the passwordless sign-in with one-time passwords, are
/// made available on the server and enable the corresponding sign-in widget on
/// the client.
///
/// Extend [EmailIdpBaseEndpoint] instead for the password based sign-in only.
/// {@category Endpoint}
class EndpointEmailIdp extends _iaic.EndpointEmailOtpIdpBase {
  EndpointEmailIdp(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'emailIdp';

  /// Starts a passwordless login by sending a one-time password to [email].
  ///
  /// The code is sent whether or not an account is registered for the email.
  /// If none is, verifying the code lets the user create a new account.
  ///
  /// Always returns a login request ID, which must be passed to
  /// [verifyOtpLoginCode] together with the one-time password.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the email is
  ///   not valid.
  /// - [EmailAccountRequestExceptionReason.tooManyAttempts] if too many
  ///   one-time passwords have been requested for the email.
  @override
  _ida.Future<_isc.UuidValue> startOtpLogin({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startOtpLogin',
        {'email': email},
      );

  /// Verifies a one-time password and returns a token to complete the login.
  ///
  /// If [EmailAccountOtpVerificationResult.accountExists] is `true`, pass the
  /// token to [finishOtpLogin] to sign in. Otherwise, have the user accept the
  /// terms (and optionally set a password if
  /// [EmailAccountOtpVerificationResult.allowPassword] is `true`) and pass it
  /// to [finishOtpRegistration] to create the account.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts to verify the code.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists for
  ///   the given [otpLoginRequestId] or [verificationCode] is invalid.
  @override
  _ida.Future<_iaic.EmailAccountOtpVerificationResult> verifyOtpLoginCode({
    required _isc.UuidValue otpLoginRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<_iaic.EmailAccountOtpVerificationResult>(
    'emailIdp',
    'verifyOtpLoginCode',
    {
      'otpLoginRequestId': otpLoginRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a passwordless login for an existing account and returns a new
  /// session.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [otpLoginToken] is
  ///   invalid or no account exists for the email.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<_iacc.AuthSuccess> finishOtpLogin({
    required String otpLoginToken,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishOtpLogin',
    {'otpLoginToken': otpLoginToken},
  );

  /// Completes a passwordless login for an email without an account, by
  /// creating a new auth user with a profile and attaching the verified email
  /// to it.
  ///
  /// Must only be called after the user accepted the terms. The [password] is
  /// optional, and may only be set if
  /// [EmailAccountOtpVerificationResult.allowPassword] was `true`.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if a password is
  ///   given but not allowed, or it does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [otpLoginToken] is
  ///   invalid or an account already exists for the email.
  ///
  /// Returns a session for the newly created user.
  @override
  _ida.Future<_iacc.AuthSuccess> finishOtpRegistration({
    required String otpLoginToken,
    String? password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishOtpRegistration',
    {
      'otpLoginToken': otpLoginToken,
      'password': password,
    },
  );

  /// Logs in the user and returns a new session.
  ///
  /// Throws an [EmailAccountLoginException] in case of errors, with reason:
  /// - [EmailAccountLoginExceptionReason.invalidCredentials] if the email or
  ///   password is incorrect.
  /// - [EmailAccountLoginExceptionReason.tooManyAttempts] if there have been
  ///   too many failed login attempts.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<_iacc.AuthSuccess> login({
    required String email,
    required String password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'login',
    {
      'email': email,
      'password': password,
    },
  );

  /// Starts the registration for a new user account with an email-based login
  /// associated to it.
  ///
  /// Upon successful completion of this method, an email will have been
  /// sent to [email] with a verification link, which the user must open to
  /// complete the registration.
  ///
  /// Returns an account request ID, which can be used to complete the
  /// registration. If the email is already registered, the returned ID will not
  /// be valid.
  ///
  /// Throws an [EmailAccountRequestException] with reason
  /// [EmailAccountRequestExceptionReason.tooManyAttempts] if too many
  /// registrations have been started for [email] within the configured
  /// timeframe.
  @override
  _ida.Future<_isc.UuidValue> startRegistration({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startRegistration',
        {'email': email},
      );

  /// Verifies an account request code and returns a token
  /// that can be used to complete the account creation.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists
  ///   for the given [accountRequestId] or [verificationCode] is invalid.
  @override
  _ida.Future<String> verifyRegistrationCode({
    required _isc.UuidValue accountRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyRegistrationCode',
    {
      'accountRequestId': accountRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a new account registration, creating a new auth user with a
  /// profile and attaching the given email account to it.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [registrationToken]
  ///   is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  ///
  /// Returns a session for the newly created user.
  @override
  _ida.Future<_iacc.AuthSuccess> finishRegistration({
    required String registrationToken,
    required String password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishRegistration',
    {
      'registrationToken': registrationToken,
      'password': password,
    },
  );

  /// Requests a password reset for [email].
  ///
  /// If the email address is registered, an email with reset instructions will
  /// be send out. If the email is unknown, this method will have no effect.
  ///
  /// Always returns a password reset request ID, which can be used to complete
  /// the reset. If the email is not registered, the returned ID will not be
  /// valid.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to request a password reset.
  ///
  @override
  _ida.Future<_isc.UuidValue> startPasswordReset({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startPasswordReset',
        {'email': email},
      );

  /// Verifies a password reset code and returns a finishPasswordResetToken
  /// that can be used to finish the password reset.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to verify the password reset.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// If multiple steps are required to complete the password reset, this endpoint
  /// should be overridden to return credentials for the next step instead
  /// of the credentials for setting the password.
  @override
  _ida.Future<String> verifyPasswordResetCode({
    required _isc.UuidValue passwordResetRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyPasswordResetCode',
    {
      'passwordResetRequestId': passwordResetRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a password reset request by setting a new password.
  ///
  /// The [verificationCode] returned from [verifyPasswordResetCode] is used to
  /// validate the password reset request.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.policyViolation] if the new
  ///   password does not comply with the password policy.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<void> finishPasswordReset({
    required String finishPasswordResetToken,
    required String newPassword,
  }) => caller.callServerEndpoint<void>(
    'emailIdp',
    'finishPasswordReset',
    {
      'finishPasswordResetToken': finishPasswordResetToken,
      'newPassword': newPassword,
    },
  );

  @override
  _ida.Future<bool> hasAccount() => caller.callServerEndpoint<bool>(
    'emailIdp',
    'hasAccount',
    {},
  );
}

/// By extending [RefreshJwtTokensEndpoint], the JWT token refresh endpoint
/// is made available on the server and enables automatic token refresh on the client.
/// {@category Endpoint}
class EndpointJwtRefresh extends _iacc.EndpointRefreshJwtTokens {
  EndpointJwtRefresh(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'jwtRefresh';

  /// Creates a new token pair for the given [refreshToken].
  ///
  /// If [refreshToken] is omitted, cookie-mode web clients fall back to the
  /// configured HttpOnly refresh cookie. When neither source is present this
  /// throws [RefreshTokenNotFoundException], the same public "no usable refresh
  /// credential" exception used for unknown refresh tokens.
  ///
  /// Can throw the following exceptions:
  /// -[RefreshTokenMalformedException]: refresh token is malformed and could
  ///   not be parsed. Not expected to happen for tokens issued by the server.
  /// -[RefreshTokenNotFoundException]: refresh token is unknown to the server.
  ///   Either the token was deleted or generated by a different server.
  /// -[RefreshTokenExpiredException]: refresh token has expired. Will happen
  ///   only if it has not been used within configured `refreshTokenLifetime`.
  /// -[RefreshTokenInvalidSecretException]: refresh token is incorrect, meaning
  ///   it does not refer to the current secret refresh token. This indicates
  ///   either a malfunctioning client or a malicious attempt by someone who has
  ///   obtained the refresh token. In this case the underlying refresh token
  ///   will be deleted, and access to it will expire fully when the last access
  ///   token is elapsed.
  ///
  /// This endpoint is unauthenticated, meaning the client won't include any
  /// authentication information with the call.
  @override
  _ida.Future<_iacc.AuthSuccess> refreshAccessToken({String? refreshToken}) =>
      caller.callServerEndpoint<_iacc.AuthSuccess>(
        'jwtRefresh',
        'refreshAccessToken',
        {'refreshToken': refreshToken},
        authenticated: false,
      );
}

/// This is an example endpoint that returns a greeting message through
/// its [hello] method.
/// {@category Endpoint}
class EndpointGreeting extends _isc.EndpointRef {
  EndpointGreeting(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'greeting';

  /// Returns a personalized greeting message: "Hello {name}".
  _ida.Future<_io9zq8y1.Greeting> hello(String name) =>
      caller.callServerEndpoint<_io9zq8y1.Greeting>(
        'greeting',
        'hello',
        {'name': name},
      );
}

/// Contributions endpoint — Dart port of FastAPI `POST/GET /contributions`.
/// Fully automatic AI verification (no human check): any failed check ->
/// nothing stored, rejection detail returned.
/// {@category Endpoint}
class EndpointContributions extends _isc.EndpointRef {
  EndpointContributions(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'contributions';

  _ida.Future<_i3h9ee3l.ContributionResult> submit({
    required int siteId,
    required String contributorName,
    required String contributorEmail,
    required String text,
    required String fileName,
    required _idt.ByteData fileData,
  }) => caller.callServerEndpoint<_i3h9ee3l.ContributionResult>(
    'contributions',
    'submit',
    {
      'siteId': siteId,
      'contributorName': contributorName,
      'contributorEmail': contributorEmail,
      'text': text,
      'fileName': fileName,
      'fileData': fileData,
    },
  );

  /// All approved contributions (port of `GET /contributions`).
  _ida.Future<List<_iyx8lrnw.Contribution>> listAll() =>
      caller.callServerEndpoint<List<_iyx8lrnw.Contribution>>(
        'contributions',
        'listAll',
        {},
      );

  /// Contributions for one site.
  _ida.Future<List<_iyx8lrnw.Contribution>> listBySite(int siteId) =>
      caller.callServerEndpoint<List<_iyx8lrnw.Contribution>>(
        'contributions',
        'listBySite',
        {'siteId': siteId},
      );
}

/// Fact chatbot — Dart port of FastAPI `GET /fact?query=&lang=`.
/// Returns {response (markdown), sourceLinks, source: "ai model"}.
/// {@category Endpoint}
class EndpointFact extends _isc.EndpointRef {
  EndpointFact(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'fact';

  _ida.Future<_ikm2pfvi.FactResult> answer({
    String? query,
    required String lang,
  }) => caller.callServerEndpoint<_ikm2pfvi.FactResult>(
    'fact',
    'answer',
    {
      'query': query,
      'lang': lang,
    },
  );
}

/// Places endpoint — port of FastAPI `GET /` (full site list) and the
/// site resolution used by /fact, /stories, /contributions and /view-3d.
/// {@category Endpoint}
class EndpointPlaces extends _isc.EndpointRef {
  EndpointPlaces(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'places';

  /// All heritage sites, ordered by name. Port of `GET /`.
  _ida.Future<List<_ivck3tm6.HeritageSite>> getAll() =>
      caller.callServerEndpoint<List<_ivck3tm6.HeritageSite>>(
        'places',
        'getAll',
        {},
      );

  /// Single site by Serverpod int id.
  _ida.Future<_ivck3tm6.HeritageSite?> getById(int id) =>
      caller.callServerEndpoint<_ivck3tm6.HeritageSite?>(
        'places',
        'getById',
        {'id': id},
      );

  /// Single site by Mongo ObjectId hex string (transition helper).
  _ida.Future<_ivck3tm6.HeritageSite?> getByMongoId(String mongoId) =>
      caller.callServerEndpoint<_ivck3tm6.HeritageSite?>(
        'places',
        'getByMongoId',
        {'mongoId': mongoId},
      );

  /// Site by name: exact (case-insensitive) first, then substring match.
  /// Port of the name branch of Python `resolve_site`.
  _ida.Future<_ivck3tm6.HeritageSite?> getByName(String name) =>
      caller.callServerEndpoint<_ivck3tm6.HeritageSite?>(
        'places',
        'getByName',
        {'name': name},
      );

  /// Number of sites currently stored.
  _ida.Future<int> count() => caller.callServerEndpoint<int>(
    'places',
    'count',
    {},
  );

  /// Seed the table when empty. Port of Python `seed_if_empty()`.
  ///
  /// Data source order: `$HERITAGE_SEED_FILE` / an explicit local
  /// `heritage_sites.json` near the server package if present, else the
  /// embedded seed data in `seed_data.dart` (Mongo export incl. generated
  /// GLB URLs — this is what Serverpod Cloud deploys use, and the default
  /// locally too).
  /// Returns the number of rows inserted (0 if already seeded).
  _ida.Future<int> seedIfEmpty() => caller.callServerEndpoint<int>(
    'places',
    'seedIfEmpty',
    {},
  );

  /// Upsert every seed record by name (insert missing, update existing
  /// fields incl. mongoId + generated GLB URL). Use after re-exporting
  /// Mongo data to pull fresh generated models into PostgreSQL without
  /// wiping the dev database. Returns the number of records processed.
  _ida.Future<int> syncSites() => caller.callServerEndpoint<int>(
    'places',
    'syncSites',
    {},
  );
}

/// Stories endpoint — Dart port of FastAPI `GET /stories`.
/// Gnani emotion-tagged story -> Timbre TTS -> MP3 on Serverpod Storage,
/// cached in `story_cache` per site + language.
/// {@category Endpoint}
class EndpointStories extends _isc.EndpointRef {
  EndpointStories(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'stories';

  _ida.Future<_iecnzmbf.StoryResult> getStory(
    int siteId, {
    required String lang,
    String? voice,
    required bool refresh,
  }) => caller.callServerEndpoint<_iecnzmbf.StoryResult>(
    'stories',
    'getStory',
    {
      'siteId': siteId,
      'lang': lang,
      'voice': voice,
      'refresh': refresh,
    },
  );
}

/// View-3D endpoint — Dart port of FastAPI `GET /view-3d` + `WS /view-3d/ws`.
///
/// `get` resolves the best ready model (Sketchfab first, then pre-generated
/// GLB). `watch` is the Serverpod streaming twin of the WebSocket route:
/// it emits the same flag payloads (generating -> ping heartbeats ->
/// glb/sketchfab | failed | unavailable) over Serverpod's managed stream.
///
/// Live generation (OpenCode agent + Sculta via the local Node sidecar)
/// only works where that sidecar runs (local dev via spdev) and only when
/// HERITAGE_ENABLE_GENERATION=1. On Serverpod Cloud it returns
/// `unavailable` and ready models serve normally — same contract as the
/// hosted FastAPI version. Generation completion is recorded through
/// [completeGeneration]/[failGeneration] (called by the finish step).
/// {@category Endpoint}
class EndpointView3d extends _isc.EndpointRef {
  EndpointView3d(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'view3d';

  /// Port of `GET /view-3d?id=`.
  _ida.Future<_i8mjxfir.View3dResult> get(int siteId) =>
      caller.callServerEndpoint<_i8mjxfir.View3dResult>(
        'view3d',
        'get',
        {'siteId': siteId},
      );

  /// Streaming twin of `WS /view-3d/ws?id=`: yields generating, ping
  /// heartbeats (~21s), then the final ready/failed/unavailable payload.
  _ida.Stream<_i8mjxfir.View3dResult> watch(int siteId) =>
      caller.callStreamingServerEndpoint<
        _ida.Stream<_i8mjxfir.View3dResult>,
        _i8mjxfir.View3dResult
      >(
        'view3d',
        'watch',
        {'siteId': siteId},
        {},
      );

  /// Record a finished generation: cache the GLB URL on the site and mark
  /// the job done. Called by the generation finish step (local worker).
  /// Requires the worker secret when HERITAGE_WORKER_SECRET is configured.
  _ida.Future<bool> completeGeneration(
    int jobId,
    String glbUrl, {
    String? workerSecret,
  }) => caller.callServerEndpoint<bool>(
    'view3d',
    'completeGeneration',
    {
      'jobId': jobId,
      'glbUrl': glbUrl,
      'workerSecret': workerSecret,
    },
  );

  /// Record a failed generation.
  _ida.Future<bool> failGeneration(
    int jobId,
    String error, {
    String? workerSecret,
  }) => caller.callServerEndpoint<bool>(
    'view3d',
    'failGeneration',
    {
      'jobId': jobId,
      'error': error,
      'workerSecret': workerSecret,
    },
  );

  /// Worker finish step: upload the generated GLB bytes to Serverpod
  /// Storage (public bucket) and record the job done — the replacement for
  /// the old Cloudinary `finish_generation.py` flow. Returns the public URL.
  _ida.Future<String> uploadGeneration(
    int jobId, {
    required String fileName,
    required _idt.ByteData fileData,
    String? workerSecret,
  }) => caller.callServerEndpoint<String>(
    'view3d',
    'uploadGeneration',
    {
      'jobId': jobId,
      'fileName': fileName,
      'fileData': fileData,
      'workerSecret': workerSecret,
    },
  );

  /// One-shot migration: copy legacy externally-hosted media (the old
  /// Cloudinary GLBs / story MP3s / contribution media still referenced by
  /// seeded rows) into Serverpod Storage and rewrite the stored URLs.
  /// Returns the number of rows migrated. Worker-secret protected.
  _ida.Future<int> migrateLegacyMedia({String? workerSecret}) =>
      caller.callServerEndpoint<int>(
        'view3d',
        'migrateLegacyMedia',
        {'workerSecret': workerSecret},
      );
}

class Modules {
  Modules(Client client) : _client = client;

  final Client _client;

  late final _iaic.Caller serverpod_auth_idp = _iaic.Caller(_client);

  late final _iacc.Caller serverpod_auth_core = _iacc.Caller(_client);
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _isc.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_isc.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
    _i85jenna.Client? httpClientOverride,
  }) : super(
         host,
         _il2as5qe.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
         httpClientOverride: httpClientOverride,
       );

  late final EndpointEmailIdp emailIdp = EndpointEmailIdp(this);

  late final EndpointJwtRefresh jwtRefresh = EndpointJwtRefresh(this);

  late final EndpointGreeting greeting = EndpointGreeting(this);

  late final EndpointContributions contributions = EndpointContributions(this);

  late final EndpointFact fact = EndpointFact(this);

  late final EndpointPlaces places = EndpointPlaces(this);

  late final EndpointStories stories = EndpointStories(this);

  late final EndpointView3d view3d = EndpointView3d(this);

  late final Modules modules = Modules(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'emailIdp': emailIdp,
    'jwtRefresh': jwtRefresh,
    'greeting': greeting,
    'contributions': contributions,
    'fact': fact,
    'places': places,
    'stories': stories,
    'view3d': view3d,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {
    'serverpod_auth_idp': modules.serverpod_auth_idp,
    'serverpod_auth_core': modules.serverpod_auth_core,
  };
}
