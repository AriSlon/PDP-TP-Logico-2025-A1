%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Base de conocimientos 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%conseguir(quienAbrio, quePaquete, figurita(numero,imagen)).

conseguir(andy, 1, 2).
conseguir(andy, 1, 4).
conseguir(andy, 2, 6).
conseguir(andy, 2, 7).
conseguir(andy, 3, 1).
conseguir(andy, 3, 3).
conseguir(andy, 3, 5).
conseguir(andy, 3, 8).

conseguir(flor, 1, 5).
conseguir(flor, 2, 5).

conseguir(bobby, 1, 3).
conseguir(bobby, 1, 5).
conseguir(bobby, 2, 7).

conseguir(lala, 1, 3).
conseguir(lala, 1, 7).
conseguir(lala, 1, 1).

conseguir(toto, 1, 1).


%intercambiar(elQueDa, elQueRecibe, figurita).

intercambiar(andy, flor, 4).
intercambiar(andy, flor, 7).

intercambiar(flor, bobby, 1).
intercambiar(flor, bobby, 4).
intercambiar(flor, bobby, 6).
intercambiar(flor, andy, 1).

intercambiar(bobby, flor, 2).

intercambiar(lala, pablito, 1).

intercambiar(toto, pablito, 2).

intercambiar(pablito, toto, 6).
intercambiar(pablito, lala, 5).

%imagen(numero, tipo, personaje).

imagen(1, basica, kitty).
imagen(1, basica, keroppi).
imagen(1, basica, kitty).
imagen(1, basica, kitty).
imagen(1, basica, kitty).
imagen(1, basica, kitty).
imagen(1, basica, kitty).
imagen(1, basica, kitty).
imagen(1, basica, kitty).

popularidad(kitty, 5).
popularidad(cinnamoroll, 4).
popularidad(badtzMaru, 2).
popularidad(keroppi, 3).
popularidad(pompompurin, 4).
popularidad(gudetama, 1).
popularidad(myMelody, 3).
popularidad(littleTwinStars, 2).
popularidad(kuromi, 5).

%% imagen(numeroFigu, tipo(personaje))
imagen(1, basica([kitty, keroppi])).
imagen(2, brillante(kitty)).
imagen(3, brillante(myMelody)).
imagen(4, basica([])).
imagen(5, rompecabezas(3)).
imagen(6, rompecabezas(3)).
imagen(7, rompecabezas(3)).

imagen(10, rompecabezas(2)).




% -------------------------------

% Generador de personas.
persona(Persona):-
  intercambiar(_, Persona, _).
persona(Persona):-
  intercambiar(Persona, _, _).
persona(Persona):-
  conseguir(Persona, _, _).

%Hay 3 figuritas que conforman un rompecabezas de un restaurante: son la 5, la 6 y la 7.


%% Implementar los requerimientos del enunciado en esta sección.

%Saber qué figuritas tiene una persona. Una persona tiene una figurita si fue 
%recibida de otra persona o la consiguió sacándola de un paquete. No importa lo 
%que haya entregado, eso quedó en el pasado

tieneFigurita(Persona, Figurita):-
  intercambiar(_, Persona, Figurita).

tieneFigurita(Persona, Figurita):-
  conseguir(Persona, _, Figurita).

%Relacionar a una persona con una figurita si la tiene repetida, que se cumple cuando consiguió la figurita en cuestión más de una vez.
%tieneFiguritaSinLaFiguritaConsultada(Persona, Figurita):-
 % tieneFigurita(Persona, UnaFigurita),
  %Figurita \= UnaFigurita.

tieneRepetida(Persona, Figurita) :-
    tieneFigurita(Persona, Figurita),          % instanciamos Figurita
    findall(1, tieneFigurita(Persona, Figurita), Lista),
    sum_list(Lista, Cantidad),
    Cantidad > 1. 

%Saber si una figurita es rara, que se cumple ante alguna de estas condiciones:
  % a. nadie la consiguió en los primeros 2 paquetes que abrió,
  % b. menos de la mitad de las personas que coleccionan las figuritas la consiguieron, y nadie la tiene repetida.



conseguirEnPrimerosPaquetes(Persona, Figurita):-
  conseguir(Persona, 1, Figurita),
  conseguir(Persona, 2, Figurita).

esRara(Figurita):-
  persona(Persona),
  forall(persona(Persona),not(conseguirEnPrimerosPaquetes(Persona, Figurita))). %no funciona con el test linea 209

esRara(Figurita):-
  findall(Persona, persona(Persona),  personas), %lista de todas las personas.
  findall(Persona, tieneFigurita(Persona, Figurita), personasConLaFigurita), %lista de todas las personas con la figurita.
  length(personas, Cantidad1),
  length(personasConLaFigurita, Cantidad2),
  Cantidad1/2 < Cantidad2.
  forall(persona(Persona),not(tieneRepetida(Persona, Figurita))).

%A partir de esta nueva información, definir un predicado que permita saber si una figurita es valiosa, que se cumple si es rara o si el nivel de atractivo de su imagen es mayor a 7.
%Si se trata de una imagen brillante, su atractivo es 5 multiplicado por la popularidad del personaje de la imagen, mientras que para las básicas es la suma de la popularidad de cada personaje que aparezca.
%Si se trata de una parte de un rompecabezas, el atractivo es 2 si el rompecabezas tiene hasta 2 partes; si tiene más partes su atractivo es 0.

figuritaEsValiosa(Figurita):-
  esRara(Figurita).

figuritaEsValiosa(Figurita):-
  atractivo(Figurita, Atractivo) > 7.

atractivo(Figurita, Atractivo):-
 imagen(Figurita, brillante(Personaje)),
 popularidad(Personaje, X),
 Atractivo is 5 * X.

atractivo(Figurita, Atractivo):-
 imagen(Figurita, basica(Personajes)),
 findall(Nivel, (member(Personaje, Personajes), popularidad(Personaje, Nivel)), PopularidadDePersonajes),
 sumlist(PopularidadDePersonajes, Atractivo).
 
atractivo(Figurita, Atractivo):-
  imagen(Figurita, rompecabezas(2)),
  Atractivo is 2.

atractivo(Figurita, Atractivo):-
  imagen(Figurita, rompecabezas(X)),
  Atractivo is 0.

imagenMasAtractivaQueTiene(Persona, Figurita):-
  atractivo(Figurita, Atractivo1),
  tieneFigurita(Persona, Figurita),
  not(
    (tieneFigurita(Persona, OtraFigurita), atractivo(OtraFigurita, Atractivo2), Atractivo1 < Atractivo2)).

/* interesante(Persona, Paquete, Interes):-
  findall(Atractivo, (member(Figurita, Paquete), 
    not(tieneFigurita(Persona, Figurita)), atractivo(Figurita, Atractivo)), NivelAtractivo),
  sumlist(NivelAtractivo, Interes).

interesante(Persona, Paquete, Interes):-
  figuritaEsValiosa(Figurita),
  Interes is Interes + 20.
 */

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

test('se puede consultar cuales figuritas repetidas tiene flor', set(X == [5])):-
  tieneRepetida(flor, X).

test('alguien que consiguio o intercambio las mismas figuritas, tiene figuritas repetidas', nondet):-
  tieneRepetida(andy, 1).

test('una figurita es rara si nadie la consiguió en los primeros 2 paquetes que abrió', nondet):-
  esRara(8).

test('una figurita no es rara si alguien la consiguió en los primeros 2 paquetes que abrió o si alguien la tiene repetida', fail):-
  esRara(1).

test('cuales son brilantes',set(X==[2,3])):-
  imagen(x,brillantes(_)).

test('hay basica',nondet):-
  imagen(Figurita,basica(_)).

test('cuales son de un rompecabeza',set(X==[5,6,7])):-
  imagen(X,rompecabeza(_)).

test('es valiosa la figura 4?',nondet):-
  figuritaEsValiosa(Figurita).

test('es valiosa la figura 5?',fail):-
  figuritaEsValiosa(Figurita).

test('es valiosa la figura 1?', nondet):-
  figuritaEsValiosa(Figurita).

/*
test('cuan interesante para Flor paq 1 figurita',set(X==[8])):-
  interesante(?).

test('cuan interesante para Toto paq 1 figurita',set(X==[0])):-
  interesante(?).

test('cuan interesante para Juanchi paq con 3,7,1 figurita',set(X==[43])):-
  interesante(?).

test('cuan interesante para Lala canje recibe de Flor la 2 y la 5 a cambio de la 1',set(X==[45])):-
  interesante(?).

test('cuan interesante para Flor canje recibe de Lala la 1 a cambio de la 2 y 5',set(X==[8])):-
  interesante(?).

test('negocio Pablo canjea 1 por 5 con Lala',nondet):-
  negocio(?).

test('negocio Toto canjea 2 por 6 con Pablito',fail):-
  negocio(?).

test('que figura necesita con urgencia Andy?',set(X==[9])):-
  necesitaUrgente(?).

test('Flor necesita con urgencia la figura 6??',nondet):-
  necesitaUrgente(?).
*/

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

