function fn() {
  var env = karate.env || 'qa';

  function uniqueName() {
    return java.util.UUID.randomUUID().toString().substring(0, 8);
  }

  var config = {
    uniqueName: uniqueName,
    env: env,
    baseUrlEmpleados: karate.properties[env + '.baseUrl.empleados']
      || karate.properties['qa.baseUrl.empleados']
      || 'http://localhost:8081/api/v1',
    baseUrlNomina: karate.properties[env + '.baseUrl.nomina']
      || karate.properties['qa.baseUrl.nomina']
      || 'http://localhost:8082/api/v1',
    auth: {
      type: karate.properties['auth.type'] || 'bearer',
      token: karate.properties['auth.token'],
      tokenUrl: karate.properties['auth.tokenUrl'],
      clientId: karate.properties['auth.clientId'],
      clientSecret: karate.properties['auth.clientSecret'],
      username: karate.properties['auth.username'],
      password: karate.properties['auth.password'],
      loginPath: karate.properties['auth.loginPath']
    },
    paths: {
      empleados: '/employees',
      payroll: '/payroll'
    }
  };

  karate.configure('connectTimeout', 15000);
  karate.configure('readTimeout', 15000);

  return config;
}
