@regression
Feature: Generación de PDF de nómina — HU-04

  Background:
    * configure retry = { count: 10, interval: 500 }

  @smoke @regression
  Scenario: Generación exitosa del PDF con campos correctos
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
    Given path paths.payroll + '/' + idNomina + '/confirm'
    When method patch
    Then status 200
    Given path paths.payroll + '/' + idNomina + '/pdf'
    When method get
    Then status 200
    And match responseHeaders['Content-Type'][0] contains 'pdf'

  @regression @negative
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
