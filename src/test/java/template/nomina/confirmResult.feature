@regression
Feature: Confirmación del resultado de nómina — HU-04

  Background:
    * def schemaNomina = read('classpath:schemas/nomina/nomina-response.json')
    * configure retry = { count: 10, interval: 500 }

  @smoke @regression
  Scenario: [TC-029] Resumen muestra todos los campos del cálculo
    * def nuevoEmpleado = read('classpath:data/nomina/tc001-empleado-tiempo-completo.json')
    * set nuevoEmpleado.name = uniqueName()
    Given url baseUrlEmpleados
    And path paths.empleados
    And request nuevoEmpleado
    When method post
    Then status 201
    * def empleadoId = response.id
    Given url baseUrlNomina
    And path paths.payroll + '/calculate/' + empleadoId
    And retry until responseStatus == 201
    When method post
    Then status 201
    * def idNomina = response.id
    Given path paths.payroll + '/' + idNomina
    When method get
    Then status 200
    And match response.deductionAmount == '#number'
    And match response.bonusAmount == '#number'
    And match response.netSalary == '#number'

  @smoke @regression
  Scenario: [TC-030] Datos del resumen coinciden con datos persistidos
    * def nuevoEmpleado = read('classpath:data/nomina/tc001-empleado-tiempo-completo.json')
    * set nuevoEmpleado.name = uniqueName()
    Given url baseUrlEmpleados
    And path paths.empleados
    And request nuevoEmpleado
    When method post
    Then status 201
    * def empleadoId = response.id
    Given url baseUrlNomina
    And path paths.payroll + '/calculate/' + empleadoId
    And retry until responseStatus == 201
    When method post
    Then status 201
    * def calculoResponse = response
    * def idNomina = response.id
    Given path paths.payroll + '/' + idNomina
    When method get
    Then status 200
    And match response.grossSalary == calculoResponse.grossSalary
    And match response.deductionAmount == calculoResponse.deductionAmount
    And match response.bonusAmount == calculoResponse.bonusAmount
    And match response.netSalary == calculoResponse.netSalary

  @smoke @regression @negative
  Scenario: [TC-032] Bloqueo de generación de PDF sin confirmar resumen
    * def nuevoEmpleado = read('classpath:data/nomina/tc001-empleado-tiempo-completo.json')
    * set nuevoEmpleado.name = uniqueName()
    Given url baseUrlEmpleados
    And path paths.empleados
    And request nuevoEmpleado
    When method post
    Then status 201
    * def empleadoId = response.id
    Given url baseUrlNomina
    And path paths.payroll + '/calculate/' + empleadoId
    And retry until responseStatus == 201
    When method post
    Then status 201
    * def idNomina = response.id
    Given path paths.payroll + '/' + idNomina + '/pdf'
    When method get
    Then status 400
    And match response.message == '#string'

  @regression
  Scenario: [TC-033] GET nómina existente retorna desglose completo
    * def nuevoEmpleado = read('classpath:data/nomina/tc001-empleado-tiempo-completo.json')
    * set nuevoEmpleado.name = uniqueName()
    Given url baseUrlEmpleados
    And path paths.empleados
    And request nuevoEmpleado
    When method post
    Then status 201
    * def empleadoId = response.id
    Given url baseUrlNomina
    And path paths.payroll + '/calculate/' + empleadoId
    And retry until responseStatus == 201
    When method post
    Then status 201
    * def idNomina = response.id
    Given path paths.payroll + '/' + idNomina
    When method get
    Then status 200
    And match response == schemaNomina
    And match response.grossSalary == '#number'
    And match response.deductionAmount == '#number'
    And match response.bonusAmount == '#number'
    And match response.netSalary == '#number'

  @regression @negative
  Scenario: [TC-034] GET nómina inexistente retorna HTTP 404
    * def nuevoEmpleado = read('classpath:data/nomina/tc001-empleado-tiempo-completo.json')
    * set nuevoEmpleado.name = uniqueName()
    Given url baseUrlEmpleados
    And path paths.empleados
    And request nuevoEmpleado
    When method post
    Then status 201
    * def empleadoId = response.id
    Given url baseUrlNomina
    And path paths.payroll + '/99999'
    When method get
    Then status 404
