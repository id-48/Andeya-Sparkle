class ApiEndpoints {

  static const String login = '/v1/login';
  static const String signup = '/v1/signup';
  static const String verifySignUpOtp = '/v1/verifySignUpOtp';
  static const String verifyLogin = '/v1/verifyLogin';
  static const String verifyLoginWithToken = '/v1/verifyLogin';
  static const String resendLoginOtp = '/v1/resendLoginOtp';
  static const String resendSignUpOtp = '/v1/resendSignUpOtp';
  static const String logout = '/v1/logout';
  static const String getCustomer = '/v1/getCustomer';
  static const String updateCustomer = '/v1/updateCustomer';
  static const String sendUpdateVerificationOtp = '/v1/sendUpdateVerificationOtp';
  static const String verifyUpdateVerificationOtp = '/v1/verifyUpdateVerificationOtp';
  static const String sendUpdateVerificationOtpEmail = '/v1/sendUpdateVerificationOtp';
  static const String verifyUpdateVerificationOtpEmail = '/v1/verifyUpdateVerificationOtp';
  static const String refreshToken = '/v1/refreshToken';
  static const String getAccessToken = '/v1/getAccessToken';
  static const String deleteCustomerOtp = '/v1/deleteCustomerOTP';
  static const String verifyDeleteCustomerOtp = '/v1/verifyDeleteCustomerOTP';
  static const String deleteCustomer = '/v1/deleteCustomer';
  
  // Device
  static const String getCustomerUnits = '/v1/getCustomerUnits';
  static const String getUnitDetails = '/v1/getUnitDetails';
  static const String updateCustomerUnit = '/v1/updateCustomerUnit';
  static const String validateSerialNo = '/v1/validateSerialNo';
  static const String registerDevice = '/v1/registerDevice';
  
  // Share Device
  static const String checkCustomerExists = '/v1/checkCustomerExists';
  static const String shareUnit = '/v1/shareUnit';
  static const String getCustomerSharedUnits = '/v1/getCustomerSharedUnits';
  
  // Filter Indicator
  static const String getValue = '/v1/valuestore/getValue';
}


