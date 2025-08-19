%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Base de conocimientos 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


%tener(persona, nroFigurita, paquete(nroPaquete))
%tener(persona, nroFigurita, intercambio(quienSeLoDio))

tener(andy, 2, paquete(1)).
tener(andy, 4, paquete(1)).
tener(andy, 6, paquete(2)).
tener(andy, 7, paquete(2)).
tener(andy, 8, paquete(3)).
tener(andy, 1, paquete(3)).
tener(andy, 3, paquete(3)).
tener(andy, 5, paquete(3)).
tener(andy, 1, intercambio(flor)).

tener(flor, 5, paquete(1)).
tener(flor, 5, paquete(2)).
tener(flor, 4, intercambio(andy)).
tener(flor, 7, intercambio(andy)).
tener(flor, 2, intercambio(bobby)).

tener(bobby, 3, paquete(1)).
tener(bobby, 5, paquete(1)).
tener(bobby, 7, paquete(2)).
tener(bobby, 1, intercambio(flor)).
tener(bobby, 4, intercambio(flor)).
tener(bobby, 6, intercambio(flor)).

tener(lala, 3, paquete(1)).
tener(lala, 7, paquete(1)).
tener(lala, 1, paquete(1)).
tener(lala, 5, intercambio(pablito)).

tener(toto, 1, paquete(1)).
tener(toto, 6, intercambio(pablito)).


% -------------------------------

%Saber qué figuritas tiene una persona. Una persona tiene una figurita si fue recibida de otra persona o la consiguió sacándola de un paquete. No importa lo que haya entregado, eso quedó en el pasado.

tieneFigurita(Persona, Figurita):-
  tener(Persona, Figurita, _).

%Relacionar a una persona con una figurita si la tiene repetida, que se cumple cuando consiguió la figurita en cuestión más de una vez.

tieneRepetida(Persona, Figurita):-
  tener(Persona, Figurita, Origen),
  tener(Persona, Figurita, OtroOrigen),
  Origen \= OtroOrigen.


%Saber si una figurita es rara, que se cumple ante alguna de estas condiciones:
  % a. nadie la consiguió en los primeros 2 paquetes que abrió,
  % b. menos de la mitad de las personas que coleccionan las figuritas la consiguieron, y nadie la tiene repetida.

persona(Persona):-
  tener(Persona, _, _).

figurita(Figurita):-
  tener(_, Figurita, _).

tenerEnPrimerosPaquetes(Persona, Figurita) :-
  tener(Persona, Figurita, paquete(Numero)),
  Numero =< 2.

esRara(Figurita):-
  figurita(Figurita), %%Inversibilidad (?)
  forall(tieneFigurita(Persona, Figurita), not(tenerEnPrimerosPaquetes(Persona, Figurita))).

esRara(Figurita):- %%REVISAR PREDICADOS GENERADORES.
  figurita(Figurita),
  findall(Persona, persona(Persona), listaPersonas),
  length(listaPersonas, TamanioListaPersonas),
  findall(OtraPersona, tieneFigurita(OtraPersona, Figurita), listaPersonasConLaFigurita),
  length(listaPersonasConLaFigurita, TamanioListaPersonasConLaFigurita),
  TamanioListaPersonas/2 > TamanioListaPersonasConLaFigurita,
  forall(persona(Persona), not(tieneRepetida(Persona, Figurita))).

popularidad(kitty, 5).
popularidad(cinnamoroll, 4).
popularidad(badtzMaru, 2).
popularidad(keroppi, 3).
popularidad(pompompurin, 4).
popularidad(gudetama, 1).
popularidad(myMelody, 3).
popularidad(littleTwinStars, 2).
popularidad(kuromi, 5).

%% imagen(numeroFigurita, basica(personaje))
imagen(1, basica([kitty, keroppi])).
imagen(2, brillante(kitty)).
imagen(3, brillante(myMelody)).
imagen(4, basica()).
imagen(5, rompecabezas(3, restaurante)).
imagen(6, rompecabezas(3, restaurante)).
imagen(7, rompecabezas(3, restaurante)).
imagen(8, basica([kitty, cinnamoroll, badtzMaru, keroppi, pompompurin, gudetama, myMelody, littleTwinStars, kuromi])).

%A partir de esta nueva información, definir un predicado que permita saber si una figurita es valiosa, que se cumple si es rara o si el nivel de atractivo de su imagen es mayor a 7.

%Si se trata de una imagen brillante, su atractivo es 5 multiplicado por la popularidad del personaje de la imagen, mientras que para las básicas es la suma de la popularidad de cada personaje que aparezca.

%Si se trata de una parte de un rompecabezas, el atractivo es 2 si el rompecabezas tiene hasta 2 partes; si tiene más partes su atractivo es 0.
personaje(Personaje):-
  popularidad(Personaje, _).

esValiosa(Figurita):-
  esRara(Figurita).

esValiosa(Figurita):-
  atractivo(Figurita, Atractivo),
  Atractivo > 7.

atractivo(Figurita, Atractivo):-
  imagen(Figurita, brillante(Personaje)),
  popularidad(Personaje, Popularidad),
  Atractivo is 5 * Popularidad.

atractivo(Figurita, Atractivo):-
  imagen(Figurita, basica(ListaDePersonajes)),
  findall(Popularidad, 
         (member(Personaje, ListaDePersonajes), popularidad(Personaje, Popularidad)), 
          ListaDePopularidades),
  sum_list(ListaDePopularidades, PopularidadTotal),
  Atractivo is PopularidadTotal.

atractivo(Figurita, Atractivo):-
  imagen(Figurita, rompecabezas(NumeroDePiezas,_)),
  NumeroDePiezas =< 2,
  Atractivo is 2.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Pruebas
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

:- begin_tests(tp).

%% Tests de referencia, borrar cuando implementen los suyos
test('se puede consultar cuales figuritas tiene bobby', set(X == [1,3, 4, 5, 6, 7])):-
  tieneFigurita(bobby, X).

test('se puede consultar cuales figuritas tiene lala', set(X == [1, 3, 5, 7])):-
  tieneFigurita(lala, X).

test('alguien que no consiguio o intercambio figuritas, no tiene figuritas', fail):-
  tieneFigurita(juanchi, X).

test('una figurita es rara si nadie la consiguió en los primeros 2 paquetes que abrió', nondet):-
  esRara(8).

test('una figurita no es rara si alguien la consiguió en los primeros 2 paquetes que abrió o si alguien la tiene repetida', fail):-
  esRara(1).

test('se puede consultar cuales figuritas son brilantes', set(X == [2,3])):-
  imagen(X, brillante(_)).

test('se puede consultar si hay figuritas basicas',nondet):-
  imagen(_, basica(_)).

test('se puede consultar cuales figuritas arman un rompecabezas de restaurante', set(X == [5,6,7])):-
  imagen(X, rompecabezas(_, restaurante)).

test('una figurita rara es valiosa', nondet):-
  esValiosa(4).

test('una figurita que no es rara ni su atractivo es mayor a 7 no es valiosa', fail):-
  esValiosa(5).

test('una figurita que su atractivo es mayor a 7 es valiosa', nondet):-
  esValiosa(1).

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

