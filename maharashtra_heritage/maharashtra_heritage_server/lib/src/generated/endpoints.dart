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
import 'dart:typed_data' as _idt;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import '../auth/email_idp_endpoint.dart' as _iuc1hd5t;
import '../auth/jwt_refresh_endpoint.dart' as _inwq3ztq;
import '../greetings/greeting_endpoint.dart' as _il624ik7;
import '../heritage/contributions_endpoint.dart' as _isl6m7o8;
import '../heritage/fact_endpoint.dart' as _ietmwlav;
import '../heritage/places_endpoint.dart' as _imxdqgr5;
import '../heritage/stories_endpoint.dart' as _imt29jgq;
import '../heritage/view3d_endpoint.dart' as _i4ldpz8y;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
    modules['serverpod_auth_idp'] = _iais.Endpoints()
      ..initializeOwnEndpoints(server);
    modules['serverpod_auth_core'] = _iacs.Endpoints()
      ..initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'emailIdp': _iuc1hd5t.EmailIdpEndpoint()
        ..initialize(
          server,
          'emailIdp',
          null,
        ),
      'jwtRefresh': _inwq3ztq.JwtRefreshEndpoint()
        ..initialize(
          server,
          'jwtRefresh',
          null,
        ),
      'greeting': _il624ik7.GreetingEndpoint()
        ..initialize(
          server,
          'greeting',
          null,
        ),
      'contributions': _isl6m7o8.ContributionsEndpoint()
        ..initialize(
          server,
          'contributions',
          null,
        ),
      'fact': _ietmwlav.FactEndpoint()
        ..initialize(
          server,
          'fact',
          null,
        ),
      'places': _imxdqgr5.PlacesEndpoint()
        ..initialize(
          server,
          'places',
          null,
        ),
      'stories': _imt29jgq.StoriesEndpoint()
        ..initialize(
          server,
          'stories',
          null,
        ),
      'view3d': _i4ldpz8y.View3dEndpoint()
        ..initialize(
          server,
          'view3d',
          null,
        ),
    };
    connectors['emailIdp'] = _is.EndpointConnector(
      name: 'emailIdp',
      endpoint: endpoints['emailIdp']!,
      methodConnectors: {
        'startOtpLogin': _is.MethodConnector(
          name: 'startOtpLogin',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startOtpLogin(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyOtpLoginCode': _is.MethodConnector(
          name: 'verifyOtpLoginCode',
          params: {
            'otpLoginRequestId': _is.ParameterDescription(
              name: 'otpLoginRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyOtpLoginCode(
                    session,
                    otpLoginRequestId: params['otpLoginRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishOtpLogin': _is.MethodConnector(
          name: 'finishOtpLogin',
          params: {
            'otpLoginToken': _is.ParameterDescription(
              name: 'otpLoginToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishOtpLogin(
                    session,
                    otpLoginToken: params['otpLoginToken'],
                  ),
        ),
        'finishOtpRegistration': _is.MethodConnector(
          name: 'finishOtpRegistration',
          params: {
            'otpLoginToken': _is.ParameterDescription(
              name: 'otpLoginToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishOtpRegistration(
                    session,
                    otpLoginToken: params['otpLoginToken'],
                    password: params['password'],
                  ),
        ),
        'login': _is.MethodConnector(
          name: 'login',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint).login(
                    session,
                    email: params['email'],
                    password: params['password'],
                  ),
        ),
        'startRegistration': _is.MethodConnector(
          name: 'startRegistration',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startRegistration(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyRegistrationCode': _is.MethodConnector(
          name: 'verifyRegistrationCode',
          params: {
            'accountRequestId': _is.ParameterDescription(
              name: 'accountRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyRegistrationCode(
                    session,
                    accountRequestId: params['accountRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishRegistration': _is.MethodConnector(
          name: 'finishRegistration',
          params: {
            'registrationToken': _is.ParameterDescription(
              name: 'registrationToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishRegistration(
                    session,
                    registrationToken: params['registrationToken'],
                    password: params['password'],
                  ),
        ),
        'startPasswordReset': _is.MethodConnector(
          name: 'startPasswordReset',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startPasswordReset(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyPasswordResetCode': _is.MethodConnector(
          name: 'verifyPasswordResetCode',
          params: {
            'passwordResetRequestId': _is.ParameterDescription(
              name: 'passwordResetRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyPasswordResetCode(
                    session,
                    passwordResetRequestId: params['passwordResetRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishPasswordReset': _is.MethodConnector(
          name: 'finishPasswordReset',
          params: {
            'finishPasswordResetToken': _is.ParameterDescription(
              name: 'finishPasswordResetToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'newPassword': _is.ParameterDescription(
              name: 'newPassword',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishPasswordReset(
                    session,
                    finishPasswordResetToken:
                        params['finishPasswordResetToken'],
                    newPassword: params['newPassword'],
                  ),
        ),
        'hasAccount': _is.MethodConnector(
          name: 'hasAccount',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .hasAccount(session),
        ),
      },
    );
    connectors['jwtRefresh'] = _is.EndpointConnector(
      name: 'jwtRefresh',
      endpoint: endpoints['jwtRefresh']!,
      methodConnectors: {
        'refreshAccessToken': _is.MethodConnector(
          name: 'refreshAccessToken',
          params: {
            'refreshToken': _is.ParameterDescription(
              name: 'refreshToken',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['jwtRefresh'] as _inwq3ztq.JwtRefreshEndpoint)
                      .refreshAccessToken(
                        session,
                        refreshToken: params['refreshToken'],
                      ),
        ),
      },
    );
    connectors['greeting'] = _is.EndpointConnector(
      name: 'greeting',
      endpoint: endpoints['greeting']!,
      methodConnectors: {
        'hello': _is.MethodConnector(
          name: 'hello',
          params: {
            'name': _is.ParameterDescription(
              name: 'name',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['greeting'] as _il624ik7.GreetingEndpoint).hello(
                    session,
                    params['name'],
                  ),
        ),
      },
    );
    connectors['contributions'] = _is.EndpointConnector(
      name: 'contributions',
      endpoint: endpoints['contributions']!,
      methodConnectors: {
        'submit': _is.MethodConnector(
          name: 'submit',
          params: {
            'siteId': _is.ParameterDescription(
              name: 'siteId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'contributorName': _is.ParameterDescription(
              name: 'contributorName',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'contributorEmail': _is.ParameterDescription(
              name: 'contributorEmail',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'text': _is.ParameterDescription(
              name: 'text',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'fileName': _is.ParameterDescription(
              name: 'fileName',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'fileData': _is.ParameterDescription(
              name: 'fileData',
              type: _is.getType<_idt.ByteData>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['contributions']
                          as _isl6m7o8.ContributionsEndpoint)
                      .submit(
                        session,
                        siteId: params['siteId'],
                        contributorName: params['contributorName'],
                        contributorEmail: params['contributorEmail'],
                        text: params['text'],
                        fileName: params['fileName'],
                        fileData: params['fileData'],
                      ),
        ),
        'listAll': _is.MethodConnector(
          name: 'listAll',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['contributions']
                          as _isl6m7o8.ContributionsEndpoint)
                      .listAll(session),
        ),
        'listBySite': _is.MethodConnector(
          name: 'listBySite',
          params: {
            'siteId': _is.ParameterDescription(
              name: 'siteId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['contributions']
                          as _isl6m7o8.ContributionsEndpoint)
                      .listBySite(
                        session,
                        params['siteId'],
                      ),
        ),
      },
    );
    connectors['fact'] = _is.EndpointConnector(
      name: 'fact',
      endpoint: endpoints['fact']!,
      methodConnectors: {
        'answer': _is.MethodConnector(
          name: 'answer',
          params: {
            'query': _is.ParameterDescription(
              name: 'query',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'lang': _is.ParameterDescription(
              name: 'lang',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['fact'] as _ietmwlav.FactEndpoint).answer(
                session,
                query: params['query'],
                lang: params['lang'],
              ),
        ),
      },
    );
    connectors['places'] = _is.EndpointConnector(
      name: 'places',
      endpoint: endpoints['places']!,
      methodConnectors: {
        'getAll': _is.MethodConnector(
          name: 'getAll',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['places'] as _imxdqgr5.PlacesEndpoint)
                  .getAll(session),
        ),
        'getById': _is.MethodConnector(
          name: 'getById',
          params: {
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['places'] as _imxdqgr5.PlacesEndpoint).getById(
                    session,
                    params['id'],
                  ),
        ),
        'getByMongoId': _is.MethodConnector(
          name: 'getByMongoId',
          params: {
            'mongoId': _is.ParameterDescription(
              name: 'mongoId',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['places'] as _imxdqgr5.PlacesEndpoint)
                  .getByMongoId(
                    session,
                    params['mongoId'],
                  ),
        ),
        'getByName': _is.MethodConnector(
          name: 'getByName',
          params: {
            'name': _is.ParameterDescription(
              name: 'name',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['places'] as _imxdqgr5.PlacesEndpoint).getByName(
                    session,
                    params['name'],
                  ),
        ),
        'count': _is.MethodConnector(
          name: 'count',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['places'] as _imxdqgr5.PlacesEndpoint)
                  .count(session),
        ),
        'seedIfEmpty': _is.MethodConnector(
          name: 'seedIfEmpty',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['places'] as _imxdqgr5.PlacesEndpoint)
                  .seedIfEmpty(session),
        ),
        'syncSites': _is.MethodConnector(
          name: 'syncSites',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['places'] as _imxdqgr5.PlacesEndpoint)
                  .syncSites(session),
        ),
      },
    );
    connectors['stories'] = _is.EndpointConnector(
      name: 'stories',
      endpoint: endpoints['stories']!,
      methodConnectors: {
        'getStory': _is.MethodConnector(
          name: 'getStory',
          params: {
            'siteId': _is.ParameterDescription(
              name: 'siteId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'lang': _is.ParameterDescription(
              name: 'lang',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'voice': _is.ParameterDescription(
              name: 'voice',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'refresh': _is.ParameterDescription(
              name: 'refresh',
              type: _is.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['stories'] as _imt29jgq.StoriesEndpoint).getStory(
                    session,
                    params['siteId'],
                    lang: params['lang'],
                    voice: params['voice'],
                    refresh: params['refresh'],
                  ),
        ),
      },
    );
    connectors['view3d'] = _is.EndpointConnector(
      name: 'view3d',
      endpoint: endpoints['view3d']!,
      methodConnectors: {
        'get': _is.MethodConnector(
          name: 'get',
          params: {
            'siteId': _is.ParameterDescription(
              name: 'siteId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['view3d'] as _i4ldpz8y.View3dEndpoint).get(
                session,
                params['siteId'],
              ),
        ),
        'completeGeneration': _is.MethodConnector(
          name: 'completeGeneration',
          params: {
            'jobId': _is.ParameterDescription(
              name: 'jobId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'glbUrl': _is.ParameterDescription(
              name: 'glbUrl',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'workerSecret': _is.ParameterDescription(
              name: 'workerSecret',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['view3d'] as _i4ldpz8y.View3dEndpoint)
                  .completeGeneration(
                    session,
                    params['jobId'],
                    params['glbUrl'],
                    workerSecret: params['workerSecret'],
                  ),
        ),
        'failGeneration': _is.MethodConnector(
          name: 'failGeneration',
          params: {
            'jobId': _is.ParameterDescription(
              name: 'jobId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'error': _is.ParameterDescription(
              name: 'error',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'workerSecret': _is.ParameterDescription(
              name: 'workerSecret',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['view3d'] as _i4ldpz8y.View3dEndpoint)
                  .failGeneration(
                    session,
                    params['jobId'],
                    params['error'],
                    workerSecret: params['workerSecret'],
                  ),
        ),
        'uploadGeneration': _is.MethodConnector(
          name: 'uploadGeneration',
          params: {
            'jobId': _is.ParameterDescription(
              name: 'jobId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'fileName': _is.ParameterDescription(
              name: 'fileName',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'fileData': _is.ParameterDescription(
              name: 'fileData',
              type: _is.getType<_idt.ByteData>(),
              nullable: false,
            ),
            'workerSecret': _is.ParameterDescription(
              name: 'workerSecret',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['view3d'] as _i4ldpz8y.View3dEndpoint)
                  .uploadGeneration(
                    session,
                    params['jobId'],
                    fileName: params['fileName'],
                    fileData: params['fileData'],
                    workerSecret: params['workerSecret'],
                  ),
        ),
        'migrateLegacyMedia': _is.MethodConnector(
          name: 'migrateLegacyMedia',
          params: {
            'workerSecret': _is.ParameterDescription(
              name: 'workerSecret',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['view3d'] as _i4ldpz8y.View3dEndpoint)
                  .migrateLegacyMedia(
                    session,
                    workerSecret: params['workerSecret'],
                  ),
        ),
        'watch': _is.MethodStreamConnector(
          name: 'watch',
          params: {
            'siteId': _is.ParameterDescription(
              name: 'siteId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          streamParams: {},
          returnType: _is.MethodStreamReturnType.streamType,
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) => (endpoints['view3d'] as _i4ldpz8y.View3dEndpoint).watch(
                session,
                params['siteId'],
              ),
        ),
      },
    );
  }
}
