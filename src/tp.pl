%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Base de conocimientos 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%abrioPaquete(Persona, Paquete, paquete(Figuritas)).
%recibioCanje(Persona, canje(Dador, FiguritasRecibidas, FiguritasEntregadas)).

abrioPaquete(andy, 1, paquete([2,4])).
abrioPaquete(andy, 2, paquete([7,6])).
abrioPaquete(andy, 3, paquete([8,1,3,5])).
abrioPaquete(flor, 1, paquete([5])).
abrioPaquete(flor, 2, paquete([5])).
abrioPaquete(bobby, 1, paquete([3,5])).
abrioPaquete(bobby, 2, paquete([7])).
abrioPaquete(toto, 1, paquete([1])).
abrioPaquete(lala, 1, paquete([3,7,1])).

recibioCanje(andy, canje(flor, [1], [])).
recibioCanje(flor, canje(andy, [4,7], [])).
recibioCanje(flor, canje(bobby, [2], [1,4,6])).
recibioCanje(pablito, canje(lala, [1], [])).
recibioCanje(pablito, toto(lala, [2], [])).
recibioCanje(lala, canje(pablito, [5], [])).
recibioCanje(toto, canje(pablito, [6], [])).

% popularidad(personaje, puntaje)

popularidad(kitty, 5).
popularidad(cinnamoroll, 4).
popularidad(badtzMaru, 2).
popularidad(keroppi, 3).
popularidad(pompompurin, 4).
popularidad(gudetama, 1).
popularidad(myMelody, 3).
popularidad(littleTwinStars, 2).
popularidad(kuromi, 5).

% imagen(numeroFigurita, basica(personaje)) 
% imagen(numeroFigurita, brillante(personajes)) 
% imagen(numeroFigurita, rompecabezas(nroPiezas, imagenQueForma))

imagen(1, basica([kitty, keroppi])).
imagen(2, brillante(kitty)).
imagen(3, brillante(myMelody)).
imagen(4, basica([])).
imagen(5, rompecabezas(3, restaurante)).
imagen(6, rompecabezas(3, restaurante)).
imagen(7, rompecabezas(3, restaurante)).
imagen(9, brillante(littleTwinStars)).

imagen(8, basica(ListaDeTodosLosPersonajes)):-
    findall(Personaje, popularidad(Personaje,_), ListaDeTodosLosPersonajes).

coleccionista(Persona):- 
  tiene(Persona, _, _).

coleccionista(juanchi).

figurita(Figurita):-
  imagen(Figurita, _).

tiene(Persona, Figurita, nroPaquete(Paquete)):-
  abrioPaquete(Persona, Paquete, paquete(Figuritas)),
  member(Figurita, Figuritas).

tiene(Persona, Figurita, dador(Dador)):-
  recibioCanje(Persona, canje(Dador, Figuritas, _)),
  member(Figurita, Figuritas).

tiene(Persona, Figurita, dador(Dador)):-
  recibioCanje(_, canje(Persona, Dador, Figuritas)),
  member(Figurita, Figuritas).

tieneFigurita(Persona, Figurita):-
  tiene(Persona, Figurita, _).

tieneRepetida(Persona, Figurita):-
  tiene(Persona, Figurita, Origen),
  tiene(Persona, Figurita, OtroOrigen),
  Origen \= OtroOrigen.

tieneEnPrimerosPaquetes(Persona, Figurita, PrimerosPaquetes) :-
  tiene(Persona, Figurita, nroPaquete(Numero)),
  Numero =< PrimerosPaquetes.

listaDePersonas(ListaPersonas):-  
  findall(Persona, coleccionista(Persona), ListaPersonasConRepetidos),
  list_to_set(ListaPersonasConRepetidos, ListaPersonas).

listaDePersonasConFigurita(Figurita, ListaPersonasConFigurita):- 
  figurita(Figurita), 
  findall(Persona, tieneFigurita(Persona, Figurita), ListaPersonasConFiguritaConRepetidos),
  list_to_set(ListaPersonasConFiguritaConRepetidos, ListaPersonasConFigurita).

esRara(Figurita):-
  figurita(Figurita),
  forall(tieneFigurita(Persona, Figurita), not(tieneEnPrimerosPaquetes(Persona, Figurita, 2))).

esRara(Figurita):- 
  listaDePersonas(ListaPersonas),  
  listaDePersonasConFigurita(Figurita, ListaPersonasConFigurita),
  length(ListaPersonas, CantidadDePersonas),
  length(ListaPersonasConFigurita, CantidadDePersonasConFigurita),
  CantidadDePersonas/2 > CantidadDePersonasConFigurita,
  forall(coleccionista(Persona), not(tieneRepetida(Persona, Figurita))).

personaje(Personaje):-
  popularidad(Personaje, _).

esValiosa(Figurita):-
  esRara(Figurita).

esValiosa(Figurita):-
  imagen(Figurita, Imagen),
  atractivo(Imagen, Atractivo),
  Atractivo > 7.

atractivo(brillante(Personaje), Atractivo):-
  popularidad(Personaje, Popularidad),
  Atractivo is 5 * Popularidad.

atractivo(basica(ListaDePersonajes), Atractivo):- 
  findall(Popularidad,   (member(Personaje, ListaDePersonajes), popularidad(Personaje, Popularidad)), ListaDePopularidades),
  sum_list(ListaDePopularidades, PopularidadTotal),
  Atractivo is PopularidadTotal.

atractivo(rompecabezas(NumeroDePiezas,_), Atractivo):-
  NumeroDePiezas =< 2,
  Atractivo is 2.

atractivo(rompecabezas(NumeroDePiezas,_), Atractivo):-
  NumeroDePiezas > 2,
  Atractivo is 0.

imagenMasAtractiva(Persona, Imagen):- 
  imagen(Figurita, Imagen),
  tieneFigurita(Persona, Figurita),
  atractivo(Imagen, Atractivo),
  forall((tieneFigurita(Persona, OtraFigurita), imagen(OtraFigurita, OtraImagen), atractivo(OtraImagen, OtroAtractivo), Figurita \= OtraFigurita), Atractivo > OtroAtractivo).

cuanInteresanteEs(Persona, paqueteDeFiguritas(Paquete), NivelDeInteres):-
  coleccionista(Persona),
  nivelDeInteres(Persona, Paquete, NivelDeInteres).

cuanInteresanteEs(Persona, canje(_, FiguritasRecibidas, _), NivelDeInteres):-
  coleccionista(Persona),
  nivelDeInteres(Persona, FiguritasRecibidas, NivelDeInteres).

nivelDeInteres(Persona, Figuritas, NivelDeInteres):-
  interesBase(Persona, Figuritas, NivelDeInteresBase),
  bonusDeInteres(Figuritas, NivelDeInteresBase, NivelDeInteres).

nivelDeInteres(Persona, Figuritas, NivelDeInteres):-
  noHayNingunaRara(Figuritas),
  interesBase(Persona, Figuritas, NivelDeInteres).  

interesBase(Persona, Figuritas, NivelDeInteres):-
  findall(Atractivo, (member(Figurita, Figuritas), not(tieneFigurita(Persona, Figurita)), imagen(Figurita, Imagen), atractivo(Imagen, Atractivo)), ListaDeAtractivos),
  sum_list(ListaDeAtractivos, NivelDeInteres).

bonusDeInteres(Figuritas, NivelDeInteresBase, NivelDeInteres):-
  member(Figurita, Figuritas),
  esRara(Figurita),
  NivelDeInteres is NivelDeInteresBase + 20.

noHayNingunaRara(Figuritas):-
  not((member(Figurita, Figuritas), esRara(Figurita))).

tieneFiguritasQueDiceTener(Persona, Figuritas):- 
  coleccionista(Persona), 
  forall(member(Figurita, Figuritas), tieneFigurita(Persona, Figurita)).

esValido(_, paquete(Figuritas)):-
  forall(member(Figurita, Figuritas), figurita(Figurita)).

esValido(Persona, canje(Dador, FiguritasRecibidas, FiguritasEntregadas)):-
  tieneFiguritasQueDiceTener(Persona, FiguritasEntregadas),
  tieneFiguritasQueDiceTener(Dador, FiguritasRecibidas).

haceNegocio(_, canje(_, FiguritasRecibidas, FiguritasEntregadas)):-
  member(Figurita, FiguritasRecibidas),
  esValiosa(Figurita),
  forall(member(OtraFigurita, FiguritasEntregadas), not(esValiosa(OtraFigurita))).
  
noTieneFigurita(Persona, FiguritaFaltante):-
  figurita(FiguritaFaltante),
  coleccionista(Persona),
  not(tieneFigurita(Persona, FiguritaFaltante)).

consigioTodasMenosUna(Persona, FiguritaFaltante):-
  forall((figurita(OtraFigurita), FiguritaFaltante \= OtraFigurita), tieneFigurita(Persona, OtraFigurita)).

formaParteDeRompezabezasQueYaTienePiezas(Persona, FiguritaFaltante):-
  noTieneFigurita(Persona, FiguritaFaltante),
  imagen(FiguritaFaltante, rompecabezas(_, ImagenQueForma)),
  imagen(OtraFigurita, rompecabezas(_, ImagenQueForma)),
  tieneFigurita(Persona, OtraFigurita),
  FiguritaFaltante \=  OtraFigurita.

necesitaConUrgencia(Persona, FiguritaFaltante):-
  noTieneFigurita(Persona, FiguritaFaltante),
  consigioTodasMenosUna(Persona, FiguritaFaltante).

necesitaConUrgencia(Persona, FiguritaFaltante):-
  noTieneFigurita(Persona, FiguritaFaltante),
  formaParteDeRompezabezasQueYaTienePiezas(Persona, FiguritaFaltante).

saleGanando(Persona, canje(OtraPersona, FiguritasRecibidas, FiguritasEntregadas)):-
  cuanInteresanteEs(Persona, canje(OtraPersona, FiguritasRecibidas, FiguritasEntregadas), NivelRecibidas), 
  cuanInteresanteEs(OtraPersona, canje(Persona, FiguritasEntregadas, FiguritasRecibidas), NivelDelOtro), 
  NivelRecibidas > NivelDelOtro.

esAmenaza(Persona, Canjes):-
  coleccionista(Persona), 
  member(Canje, Canjes),
  haceNegocio(Persona, Canje),
  forall(member(OtroCanje, Canjes), saleGanando(Persona, OtroCanje)).

posiblesCanjesValidos(Persona, OtraPersona, Estilo, intercambio(Persona, OtraPersona, ListaQueDa, ListaQueRecibe)) :-
    coleccionista(Persona),
    coleccionista(OtraPersona),
    Persona \= OtraPersona,
    findall(Figurita, tieneFigurita(Persona, Figurita), FiguritasTotalesPersona),
    findall(Figurita, tieneFigurita(OtraPersona, Figurita), FiguritasTotalesOtraPersona),
    generarFiguritas(FiguritasTotalesPersona, ListaQueDa),
    ListaQueDa \= [],
    member(FiguritaRepetida, ListaQueDa),
    tieneRepetida(Persona, FiguritaRepetida),   
    generarFiguritas(FiguritasTotalesOtraPersona, ListaQueRecibe),
    ListaQueRecibe \= [],
    intersection(ListaQueDa, ListaQueRecibe, []),
    poseeEstilo(OtraPersona, Estilo, ListaQueDa, ListaQueRecibe).

generarFiguritas([], []).
generarFiguritas([X|Xs], [X|Ys]) :-
    generarFiguritas(Xs, Ys).
generarFiguritas([_|Xs], Ys) :-
    generarFiguritas(Xs, Ys).

poseeEstilo(Persona, clasico, FiguritasQueRecibe, _) :-
    forall(member(Figurita, FiguritasQueRecibe), not(tieneFigurita(Persona, Figurita))).

poseeEstilo(Persona, descartador, _, FiguritasQueDa) :-
    forall(member(Figurita, FiguritasQueDa), tieneRepetida(Persona, Figurita)).

poseeEstilo(_, cazafortunas, FiguritasQueRecibe, _ ) :-
    member(Figurita, FiguritasQueRecibe),
    esValiosa(Figurita).

poseeEstilo(Persona, urgido, FiguritasQueRecibe, _) :-
    member(Figurita, FiguritasQueRecibe),
    necesitaConUrgencia(Persona, Figurita).


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Pruebas
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

:- begin_tests(tp).

%%%%%%%%%%%%% PUNTO 1 %%%%%%%%%%%%%%%%%%%%

test('se puede consultar cuales figuritas tiene bobby', set(X == [1,3, 4, 5, 6, 7])):-
  tieneFigurita(bobby, X).

test('se puede consultar cuales figuritas tiene lala', set(X == [1, 3, 5, 7])):-
  tieneFigurita(lala, X).

test('alguien que no consiguio o intercambio figuritas, no tiene figuritas', fail):-
  tieneFigurita(juanchi, _).

%%%%%%%%%%%%% PUNTO 2 %%%%%%%%%%%%%%%%%%%%

test('se puede consultar cuales figuritas tiene repetida una persona', set(X == [5])):-
  tieneRepetida(flor, X).

test('se puede consultar si una persona tiene figuritas repetidas', nondet):-
  tieneRepetida(flor, _).

%%%%%%%%%%%%% PUNTO 3 %%%%%%%%%%%%%%%%%%%%

test('una figurita es rara si nadie la consiguió en los primeros 2 paquetes que abrió', nondet):-
  esRara(8).

test('una figurita es rara si menos de la mitad de las personas que coleccionan las figuritas la consiguieron y nadie la tiene repetida', nondet):-
  esRara(2).

test('una figurita no es rara si alguien la consiguió en los primeros 2 paquetes que abrió o si alguien la tiene repetida', fail):-
  esRara(1).

%%%%%%%%%%%%% PUNTO 4 %%%%%%%%%%%%%%%%%%%%

test('se puede consultar cuales figuritas son brilantes', set(X == [2,3,9])):-
  imagen(X, brillante(_)).

test('se puede consultar si hay figuritas basicas',nondet):-
  imagen(_, basica(_)).

test('se puede consultar cuales figuritas arman un rompecabezas de restaurante', set(X == [5,6,7])):-
  imagen(X, rompecabezas(_, restaurante)).

%%%%%%%%%%%%% PUNTO 5 %%%%%%%%%%%%%%%%%%%%

test('una figurita rara es valiosa', nondet):- 
  esValiosa(4). 

test('una figurita que no es rara ni su atractivo es mayor a 7 no es valiosa', fail):-
  esValiosa(5).

test('una figurita que su atractivo es mayor a 7 es valiosa', nondet):-
  esValiosa(1).

%%%%%%%%%%%%% PUNTO 6 %%%%%%%%%%%%%%%%%%%%

test('una paquete nuevo es valido si todas las figuritas que vienen en él estan en el album', nondet):-
  esValido(_, paquete([1,2,3,4,5])).

test('una paquete nuevo no es valido si una de las figuritas que vienen en él no esta el album', fail):-
  esValido(_, paquete([1,2,200,4])).

test('una paquete nuevo no es valido si algunas de las figuritas que vienen en él no estan el album', fail):-
  esValido(_, paquete([1,2,200,7,10000])).

test('una canje es valido si todas las figuritas dadas y todas las figuritas recibidas estan en posesion de quienes participan en el canje ', nondet):-
  esValido(andy, canje(flor, [5,7,2], [4,1,3])).

%%%%%%%%%%%%% PUNTO 7 %%%%%%%%%%%%%%%%%%%%

test('¿cuan interesante es para una persona un paquete con una figurita que no tiene?', set(X == [8])):-
  cuanInteresanteEs(flor, paqueteDeFiguritas([1]), X).

test('¿cuan interesante es para una persona un paquete con una figurita que tiene?', set(X == [0])):-
  cuanInteresanteEs(toto, paqueteDeFiguritas([1]), X).

test('¿cuan interesante es para una persona un paquete con tres figurita que no tiene y una de ellas es rara?', set(X == [43])):-
  cuanInteresanteEs(juanchi, paqueteDeFiguritas([3,7,1]), X).

test('¿cuan interesante es para una persona un canje en el que recibe dos figuritas, una que tiene y otra que no tiene (y es rara)?', set(X == [45])):-
  cuanInteresanteEs(lala, canje(flor, [2, 5], [1]), X).

test('¿cuan interesante es para una persona un canje en el que recibe una figurita que no tiene?', set(X == [8])):-
  cuanInteresanteEs(flor, canje(lala, [1], [2, 5]), X).

%%%%%%%%%%%%% PUNTO 9 %%%%%%%%%%%%%%%%%%%%

test('pablito hace negocio canjeando la 1 por la 5 con lala', nondet):-
  haceNegocio(pablito, canje(lala, [1], [5])).

test('toto hace negocio canjeando la 2 por la 6 con pablito', fail):-
  haceNegocio(toto, canje(pablito, [6], [2])).

%%%%%%%%%%%%% PUNTO 10 %%%%%%%%%%%%%%%%%%%%

test('que figuritas necesita con urgencia auna persona que tiene de la 1 a la 8?', set(X==[9])):-
  necesitaConUrgencia(andy, X).

test('una persona necesita con urgencia una figurita si forma parte de un mismo rompecabezas de otra figurita que sí consiguió.', nondet):-
  necesitaConUrgencia(flor, 6).

%%%%%%%%%%%%% PUNTO 11 %%%%%%%%%%%%%%%%%%%%

test('una persona es una amenaza si hace negocio con alguno de ellos y en todos los canjes sale ganando', nondet):-
  esAmenaza(flor, [canje(andy, [3], [5]), canje(bobby, [1], [5]), canje(lala, [3], [4])]).

test('Andy no es amenaza si no hace negocio en ninguno y en todos los canjes sale ganando', fail) :-
  esAmenaza(andy, [canje(flor, [2], [1]), canje(bobby, [3,5], [4]), canje(lala, [6,7], [8])]).

test('Bobby no es amenaza si no sale ganando en todos los canjes', fail) :-
  esAmenaza(bobby, [canje(andy, [1], [3]), canje(lala, [3,5], [4])]).

test('Pablito no es amenaza con canjes donde no hace negocio', fail) :-
  esAmenaza(pablito, [canje(andy, [1], [1]), canje(flor, [5], [1])]).

%%%%%%%%%%%%% PUNTO 12 %%%%%%%%%%%%%%%%%%%%

test('Es un canje valido que Andy de la 1 y Flor de la 5 con estilo clasico', nondet) :-
    posiblesCanjesValidos(andy, flor, clasico,intercambio(andy, flor, [1], [2])).

test('No existe un canje valido entre toto y lala', fail) :-
    posiblesCanjesValidos(toto, lala, _, _).

test('Es un canje valido que Flor de la 5 y la 2 y Toto de la 1 con estilo cazafortunas', nondet) :-
posiblesCanjesValidos(flor, pablito, cazafortunas, intercambio(flor, pablito, [5,2], [1])). 

test('Es un canje valido que Flor de la 5 y Toto de la 16 con estilo urgido', nondet) :-
    posiblesCanjesValidos(flor, toto, urgido, intercambio(flor, toto, [5], [6])).

:- end_tests(tp).

    
