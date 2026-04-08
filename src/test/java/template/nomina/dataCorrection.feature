@regression
Feature: Corrección de datos del empleado — HU-02

  Background:
    * url baseUrlEmpleados
    * configure retry = { count: 10, interval: 500 }

  @smoke @regression
  Scenario: [TC-035] Corrección exitosa del nombre del empleado
    * def nuevoEmpleado = read('classpath:data/nomina/tc002-empleado-medio-tiempo.json')
    * set nuevoEmpleado.name = uniqueName()
    Given path paths.empleados
    And request nuevoEmpleado
    When method post
    Then status 201
    * def empleadoId = response.id
    * def payload = read('classpath:data/nomina/tc035-correccion-nombre-valid.json')
    Given path paths.empleados + '/' + empleadoId
    And request payload
    When method patch
    Then status 200
    Given path paths.empleados + '/' + empleadoId
    When method get
    Then status 200
    And match response.name == payload.name

  @smoke @regression
  Scenario: [TC-036] Corrección exitosa del salario bruto
    * def nuevoEmpleado = read('classpath:data/nomina/tc001-empleado-tiempo-completo.json')
    * set nuevoEmpleado.name = uniqueName()
    Given path paths.empleados
    And request nuevoEmpleado
    When method post
    Then status 201
    * def empleadoId = response.id
    * def payload = read('classpath:data/nomina/tc036-correccion-salario-valid.json')
    Given path paths.empleados + '/' + empleadoId
    And request payload
    When method patch
    Then status 200
    Given path paths.empleados + '/' + empleadoId
    When method get
    Then status 200
    And match response.grossSalary == payload.grossSalary

  @regression @negative
  Scenario: [TC-037] Corrección fallida por nombre con caracteres especiales
    * def nuevoEmpleado = read('classpath:data/nomina/tc001-empleado-tiempo-completo.json')
    * set nuevoEmpleado.name = uniqueName()
    Given path paths.empleados
    And request nuevoEmpleado
    When method post
    Then status 201
    * def empleadoId = response.id
    * def nombreOriginal = response.name
    * def payload = read('classpath:data/nomina/tc037-correccion-nombre-especiales.json')
    Given path paths.empleados + '/' + empleadoId
    And request payload
    When method patch
    Then status 400
    And match response.message == '#string'
    Given path paths.empleados + '/' + empleadoId
    When method get
    Then status 200
    And match response.name == nombreOriginal

  @regression @negative
  Scenario: [TC-038] Corrección fallida por salario bruto negativo
    * def nuevoEmpleado = read('classpath:data/nomina/tc001-empleado-tiempo-completo.json')
    * set nuevoEmpleado.name = uniqueName()
    Given path paths.empleados
    And request nuevoEmpleado
    When method post
    Then status 201
    * def empleadoId = response.id
    * def grossSalaryOriginal = response.grossSalary
    * def payload = read('classpath:data/nomina/tc038-correccion-salario-negativo.json')
    Given path paths.empleados + '/' + empleadoId
    And request payload
    When method patch
    Then status 400
    And match response.message == '#string'
    Given path paths.empleados + '/' + empleadoId
    When method get
    Then status 200
    And match response.grossSalary == grossSalaryOriginal

  @smoke @regression @negative
  Scenario: [TC-039] Bloqueo de corrección por nómina ya calculada
    * def nuevoEmpleado = read('classpath:data/nomina/tc001-empleado-tiempo-completo.json')
    * set nuevoEmpleado.name = uniqueName()
    Given path paths.empleados
    And request nuevoEmpleado
    When method post
    Then status 201
    * def empleadoId = response.id
    Given url baseUrlNomina
    And path paths.payroll + '/calculate/' + empleadoId
    And retry until responseStatus == 201
    When method post
    Then status 201
    * def payload = read('classpath:data/nomina/tc035-correccion-nombre-valid.json')
    Given url baseUrlEmpleados
    And path paths.empleados + '/' + empleadoId
    And request payload
    When method patch
    Then status 403
    And match response.message == '#string'

  @regression
  Scenario: [TC-041] Corrección exitosa de contrato
    * def nuevoEmpleado = read('classpath:data/nomina/tc001-empleado-tiempo-completo.json')
    * set nuevoEmpleado.name = uniqueName()
    Given path paths.empleados
    And request nuevoEmpleado
    When method post
    Then status 201
    * def empleadoId = response.id
    * def idContrato = response.activeContract.id
    * def updatePayload = { contractType: 'PART_TIME', startDate: '2025-06-01' }
    Given path paths.empleados + '/' + empleadoId + '/contracts/' + idContrato
    And request updatePayload
    When method patch
    Then status 200
    Given path paths.empleados + '/' + empleadoId
    When method get
    Then status 200
    And match response.activeContract.contractType == 'PART_TIME'

  @regression @negative
  Scenario: [TC-042] Corrección fallida de contrato por tipo vacío
    * def nuevoEmpleado = read('classpath:data/nomina/tc001-empleado-tiempo-completo.json')
    * set nuevoEmpleado.name = uniqueName()
    Given path paths.empleados
    And request nuevoEmpleado
    When method post
    Then status 201
    * def empleadoId = response.id
    * def idContrato = response.activeContract.id
    * def contratoInvalido = read('classpath:data/nomina/tc014-contrato-tipo-vacio.json')
    Given path paths.empleados + '/' + empleadoId + '/contracts/' + idContrato
    And request contratoInvalido
    When method patch
    Then status 400
    And match response.message == '#string'

  @regression
  Scenario: [TC-043] Corrección exitosa de salario
    * def nuevoEmpleado = read('classpath:data/nomina/tc001-empleado-tiempo-completo.json')
    * set nuevoEmpleado.name = uniqueName()
    Given path paths.empleados
    And request nuevoEmpleado
    When method post
    Then status 201
    * def empleadoId = response.id
    * def salarioPayload = read('classpath:data/nomina/tc022-salario-valid.json')
    Given path paths.empleados + '/' + empleadoId + '/salaries'
    And request salarioPayload
    When method post
    Then status 201
    * def idSalario = response.id
    * def updatePayload = { grossSalary: 4500.00 }
    Given path paths.empleados + '/' + empleadoId + '/salaries/' + idSalario
    And request updatePayload
    When method patch
    Then status 200
    Given path paths.empleados + '/' + empleadoId
    When method get
    Then status 200
    And match response.grossSalary == 4500.00

  @regression @negative
  Scenario: [TC-044] Corrección fallida de salario por valor en cero
    * def nuevoEmpleado = read('classpath:data/nomina/tc001-empleado-tiempo-completo.json')
    * set nuevoEmpleado.name = uniqueName()
    Given path paths.empleados
    And request nuevoEmpleado
    When method post
    Then status 201
    * def empleadoId = response.id
    * def salarioPayload = read('classpath:data/nomina/tc022-salario-valid.json')
    Given path paths.empleados + '/' + empleadoId + '/salaries'
    And request salarioPayload
    When method post
    Then status 201
    * def idSalario = response.id
    * def updatePayload = read('classpath:data/nomina/tc044-correccion-salario-cero.json')
    Given path paths.empleados + '/' + empleadoId + '/salaries/' + idSalario
    And request updatePayload
    When method patch
    Then status 400
    And match response.message == '#string'
