@regression
Feature: Registro de empleados — HU-01

  Background:
    * url baseUrlEmpleados
    * def schemaEmpleado = read('classpath:schemas/nomina/empleado-response.json')

  @smoke @regression
  Scenario Outline: [TC-00<tc>] Registro exitoso con contrato <contractType>
    * def payload = read('classpath:data/nomina/<dataFile>')
    * set payload.name = uniqueName()
    Given path paths.empleados
    And request payload
    When method post
    Then status 201
    And match response.id == '#number'
    And match response.name == payload.name
    And match response.activeContract.contractType == payload.contractType
    And match response.grossSalary == payload.grossSalary
    * def empleadoId = response.id
    Given path paths.empleados + '/' + empleadoId
    When method get
    Then status 200
    And match response.name == payload.name
    And match response.activeContract.contractType == payload.contractType
    And match response.grossSalary == payload.grossSalary

    Examples:
      | tc | contractType          | dataFile                                    |
      | 1  | FULL_TIME             | tc001-empleado-tiempo-completo.json         |
      | 2  | PART_TIME             | tc002-empleado-medio-tiempo.json            |
      | 3  | PROFESSIONAL_SERVICES | tc003-empleado-servicios-profesionales.json |

  @regression @negative
  Scenario: [TC-004] Registro fallido por nombre vacío
    * def payload = read('classpath:data/nomina/tc004-empleado-nombre-vacio.json')
    Given path paths.empleados
    And request payload
    When method post
    Then status 400
    And match response.message == '#string'

  @regression @negative
  Scenario: [TC-005] Registro fallido por tipo de contrato vacío
    * def payload = read('classpath:data/nomina/tc005-empleado-contrato-vacio.json')
    Given path paths.empleados
    And request payload
    When method post
    Then status 400
    And match response.message == '#string'

  @regression @negative
  Scenario: [TC-006] Registro fallido por salario bruto ausente
    * def payload = read('classpath:data/nomina/tc006-empleado-salario-ausente.json')
    Given path paths.empleados
    And request payload
    When method post
    Then status 400
    And match response.message == '#string'

  @regression @negative
  Scenario: [TC-007] Registro fallido por salario bruto en cero
    * def payload = read('classpath:data/nomina/tc007-empleado-salario-cero.json')
    Given path paths.empleados
    And request payload
    When method post
    Then status 400
    And match response.message == '#string'

  @regression @negative
  Scenario: [TC-008] Registro fallido por salario bruto negativo
    * def payload = read('classpath:data/nomina/tc008-empleado-salario-negativo.json')
    Given path paths.empleados
    And request payload
    When method post
    Then status 400
    And match response.message == '#string'

  @regression @negative
  Scenario: [TC-009] Registro fallido por nombre con caracteres especiales
    * def payload = read('classpath:data/nomina/tc009-empleado-nombre-especiales.json')
    Given path paths.empleados
    And request payload
    When method post
    Then status 400
    And match response.message == '#string'

  @regression @negative
  Scenario: [TC-010] Registro fallido por nombre con caracteres numéricos
    * def payload = read('classpath:data/nomina/tc010-empleado-nombre-numeros.json')
    Given path paths.empleados
    And request payload
    When method post
    Then status 400
    And match response.message == '#string'

  @smoke @regression
  Scenario: [TC-011] GET empleado existente retorna HTTP 200
    * def payload = read('classpath:data/nomina/tc001-empleado-tiempo-completo.json')
    * set payload.name = uniqueName()
    Given path paths.empleados
    And request payload
    When method post
    Then status 201
    * def empleadoId = response.id
    Given path paths.empleados + '/' + empleadoId
    When method get
    Then status 200
    And match response == schemaEmpleado
    And match response.name == payload.name
    And match response.activeContract.contractType == payload.contractType
    And match response.grossSalary == payload.grossSalary

  @regression @negative
  Scenario: [TC-012] GET empleado inexistente retorna HTTP 404
    Given path paths.empleados + '/99999'
    When method get
    Then status 404

  @smoke @regression
  Scenario: [TC-013] Alta de contrato exitosa para empleado existente
    * def nuevoEmpleado = read('classpath:data/nomina/tc001-empleado-tiempo-completo.json')
    * set nuevoEmpleado.name = uniqueName()
    Given path paths.empleados
    And request nuevoEmpleado
    When method post
    Then status 201
    * def empleadoId = response.id
    * def contratoId = response.activeContract.id
    * def contratoPayload = read('classpath:data/nomina/tc013-contrato-valid.json')
    Given path paths.empleados + '/' + empleadoId + '/contracts/' + contratoId
    And request contratoPayload
    When method patch
    Then status 200
    Given path paths.empleados + '/' + empleadoId
    When method get
    Then status 200
    And match response.activeContract.contractType == contratoPayload.contractType

  @regression @negative
  Scenario: [TC-014] Alta de contrato fallida por tipo de contrato vacío
    * def nuevoEmpleado = read('classpath:data/nomina/tc001-empleado-tiempo-completo.json')
    * set nuevoEmpleado.name = uniqueName()
    Given path paths.empleados
    And request nuevoEmpleado
    When method post
    Then status 201
    * def empleadoId = response.id
    * def contratoId = response.activeContract.id
    * def contratoPayload = read('classpath:data/nomina/tc014-contrato-tipo-vacio.json')
    Given path paths.empleados + '/' + empleadoId + '/contracts/' + contratoId
    And request contratoPayload
    When method patch
    Then status 400
    And match response.message == '#string'

  @regression @negative
  Scenario: [TC-015] Alta de contrato fallida si el empleado no existe
    * def contratoPayload = read('classpath:data/nomina/tc013-contrato-valid.json')
    Given path paths.empleados + '/99999/contracts'
    And request contratoPayload
    When method post
    Then status 404

