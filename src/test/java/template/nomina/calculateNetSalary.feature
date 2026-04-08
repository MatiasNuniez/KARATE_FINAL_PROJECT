@regression
Feature: Cálculo de salario neto — HU-03

  Background:
    * def schemaNomina = read('classpath:schemas/nomina/nomina-response.json')
    * configure retry = { count: 10, interval: 500 }

  @smoke @regression
  Scenario Outline: [TC-0<tc>] Cálculo correcto para contrato <contractType>
    * def nuevoEmpleado = read('classpath:data/nomina/<dataFile>')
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
    And match response.deductionAmount == <deduccion>
    And match response.bonusAmount == <bonificacion>
    And match response.netSalary == <salarioNeto>

    Examples:
      | tc  | contractType          | dataFile                                    | deduccion | bonificacion | salarioNeto |
      | 16  | FULL_TIME             | tc001-empleado-tiempo-completo.json         | 283.50    | 249.90       | 2966.40     |
      | 17  | PART_TIME             | tc002-empleado-medio-tiempo.json            | 141.75    | 124.95       | 1483.20     |
      | 18  | PROFESSIONAL_SERVICES | tc003-empleado-servicios-profesionales.json | 400.00    | 0.00         | 4600.00     |

  @regression
  Scenario Outline: [TC-0<tc>] Formato de 2 decimales en <contractType>
    * def nuevoEmpleado = read('classpath:data/nomina/<dataFile>')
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
    And match response.deductionAmount == '#number'
    And match response.bonusAmount == '#number'
    And match response.netSalary == '#number'
    * def dedStr = response.deductionAmount + ''
    * def bonStr = response.bonusAmount + ''
    * def netoStr = response.netSalary + ''
    * match dedStr == '#regex ^\\d+\\.\\d{2}$'
    * match bonStr == '#regex ^\\d+\\.\\d{2}$'
    * match netoStr == '#regex ^\\d+\\.\\d{2}$'

    Examples:
      | tc  | contractType          | dataFile                                    |
      | 19  | FULL_TIME             | tc001-empleado-tiempo-completo.json         |
      | 20  | PROFESSIONAL_SERVICES | tc003-empleado-servicios-profesionales.json |
      | 27  | PART_TIME             | tc002-empleado-medio-tiempo.json            |

  @regression @negative
  Scenario: [TC-021] Cálculo bloqueado si el empleado no existe
    Given url baseUrlNomina
    And path paths.payroll + '/calculate/99999'
    When method post
    Then status 404
    And match response.message == '#string'

  @smoke @regression
  Scenario: [TC-022] Alta de salario exitosa
    * def nuevoEmpleado = read('classpath:data/nomina/tc001-empleado-tiempo-completo.json')
    * set nuevoEmpleado.name = uniqueName()
    Given url baseUrlEmpleados
    And path paths.empleados
    And request nuevoEmpleado
    When method post
    Then status 201
    * def empleadoId = response.id
    * def salarioPayload = read('classpath:data/nomina/tc022-salario-valid.json')
    Given path paths.empleados + '/' + empleadoId + '/salaries'
    And request salarioPayload
    When method post
    Then status 201
    Given path paths.empleados + '/' + empleadoId
    When method get
    Then status 200
    And match response.grossSalary == salarioPayload.grossSalary

  @regression @negative
  Scenario: [TC-023] Alta de salario fallida por valor negativo
    * def nuevoEmpleado = read('classpath:data/nomina/tc001-empleado-tiempo-completo.json')
    * set nuevoEmpleado.name = uniqueName()
    Given url baseUrlEmpleados
    And path paths.empleados
    And request nuevoEmpleado
    When method post
    Then status 201
    * def empleadoId = response.id
    * def salarioPayload = read('classpath:data/nomina/tc023-salario-negativo.json')
    Given path paths.empleados + '/' + empleadoId + '/salaries'
    And request salarioPayload
    When method post
    Then status 400

  @regression @negative
  Scenario: [TC-024] Alta de salario fallida por valor en cero
    * def nuevoEmpleado = read('classpath:data/nomina/tc001-empleado-tiempo-completo.json')
    * set nuevoEmpleado.name = uniqueName()
    Given url baseUrlEmpleados
    And path paths.empleados
    And request nuevoEmpleado
    When method post
    Then status 201
    * def empleadoId = response.id
    * def salarioPayload = read('classpath:data/nomina/tc024-salario-cero.json')
    Given path paths.empleados + '/' + empleadoId + '/salaries'
    And request salarioPayload
    When method post
    Then status 400
    And match response.message == '#string'

  @smoke @regression
  Scenario: [TC-025] Resultado de nómina persistido correctamente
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
    And match response.grossSalary == 3000.00
    And match response.deductionAmount == 283.50
    And match response.bonusAmount == 249.90
    And match response.netSalary == 2966.40
    And match response.createdAt == '#string'

  @regression
  Scenario: [TC-026] Fechas se guardan correctamente
    * def nuevoEmpleado = read('classpath:data/nomina/tc001-empleado-tiempo-completo.json')
    * set nuevoEmpleado.name = uniqueName()
    Given url baseUrlEmpleados
    And path paths.empleados
    And request nuevoEmpleado
    When method post
    Then status 201
    * def empleadoId = response.id
    * def salarioPayload = read('classpath:data/nomina/tc022-salario-valid.json')
    Given path paths.empleados + '/' + empleadoId + '/salaries'
    And request salarioPayload
    When method post
    Then status 201
    Given url baseUrlNomina
    And path paths.payroll + '/calculate/' + empleadoId
    And retry until responseStatus == 201
    When method post
    Then status 201
    * def idNomina = response.id
    Given path paths.payroll + '/' + idNomina
    When method get
    Then status 200
    And match response.createdAt == '#string'
    And match response.updatedAt == '#string'
