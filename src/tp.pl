%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Base de conocimientos 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% Implementar los requerimientos del enunciado en esta sección.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Pruebas
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

:- begin_tests(tp).

%% Tests de referencia, borrar cuando implementen los suyos

%% Testeo de consultas que esperan que sean ciertas para individuos puntuales
test(unoEsMenorQueDos, nondet):-
  1 < 2.

%% Testeo de consultas que esperan que sean falsas para individuos puntuales
test(unoNoEsMayorQueDos, fail):-
  1 > 2.

%% Testeo de consultas existenciales con múltiples respuestas => inversibilidad
test(numerosQueEstanEntre1y3, set(X == [1, 2, 3])):-
  between(1, 3, X).

:- end_tests(tp).
