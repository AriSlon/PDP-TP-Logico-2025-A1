%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Base de conocimientos 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Estructura de los hechos: tiene(persona, nroFigurita, paquete(nroPaquete)) | tiene(persona, nroFigurita, intercambio(quienSeLoDio))

tiene(andy, 2, nroPaquete(1)).
tiene(andy, 4, nroPaquete(1)).
tiene(andy, 6, nroPaquete(2)).
tiene(andy, 7, nroPaquete(2)).
tiene(andy, 8, nroPaquete(3)).
tiene(andy, 1, nroPaquete(3)).
tiene(andy, 3, nroPaquete(3)).
tiene(andy, 5, nroPaquete(3)).
tiene(andy, 1, dador(flor)).

tiene(flor, 5, nroPaquete(1)).
tiene(flor, 5, nroPaquete(2)).
tiene(flor, 4, dador(andy)).
tiene(flor, 7, dador(andy)).
tiene(flor, 2, dador(bobby)).

tiene(bobby, 3, nroPaquete(1)).
tiene(bobby, 5, nroPaquete(1)).
tiene(bobby, 7, nroPaquete(2)).
tiene(bobby, 1, dador(flor)).
tiene(bobby, 4, dador(flor)).
tiene(bobby, 6, dador(flor)).

tiene(lala, 3, nroPaquete(1)).
tiene(lala, 7, nroPaquete(1)).
tiene(lala, 1, nroPaquete(1)).
tiene(lala, 5, dador(pablito)).

tiene(pablito, 1, dador(lala)).

tiene(toto, 1, nroPaquete(1)).
tiene(toto, 6, dador(pablito)).

tiene(raul, 7, nroPaquete(1)).

% Estructura de los hechos: popularidad(personaje, puntaje)

popularidad(kitty, 5).
popularidad(cinnamoroll, 4).
popularidad(badtzMaru, 2).
popularidad(keroppi, 3).
popularidad(pompompurin, 4).
popularidad(gudetama, 1).
popularidad(myMelody, 3).
popularidad(littleTwinStars, 2).
popularidad(kuromi, 5).

% Estructura de los hechos: imagen(numeroFigurita, basica(personaje)) | imagen(numeroFigurita, brillante(personajes)) | imagen(numeroFigurita, rompecabezas(nroPiezas, imagenQueForma))

imagen(1, basica([kitty, keroppi])).
imagen(2, brillante(kitty)).
imagen(3, brillante(myMelody)).
imagen(4, basica()).
imagen(5, rompecabezas(3, restaurante)).
imagen(6, rompecabezas(3, restaurante)).
imagen(7, rompecabezas(3, restaurante)).
imagen(8, basica([kitty, cinnamoroll, badtzMaru, keroppi, pompompurin, gudetama, myMelody, littleTwinStars, kuromi])).

%%figurita(9). %agrego la novena figurita que sirve para uno de los tests del punto 10

% -------------------------------

%Saber qué figuritas tiene una persona. Una persona tiene una figurita si fue recibida de otra persona o la consiguió sacándola de un paquete. No importa lo que haya entregado, eso quedó en el pasado.

tieneFigurita(Persona, Figurita):-
  tiene(Persona, Figurita, _).

%Relacionar a una persona con una figurita si la tiene repetida, que se cumple cuando consiguió la figurita en cuestión más de una vez.

tieneRepetida(Persona, Figurita):-
  tiene(Persona, Figurita, Origen),
  tiene(Persona, Figurita, OtroOrigen),
  Origen \= OtroOrigen.

%Saber si una figurita es rara, que se cumple ante alguna de estas condiciones:
  % a. nadie la consiguió en los primeros 2 paquetes que abrió,
  % b. menos de la mitad de las personas que coleccionan las figuritas la consiguieron, y nadie la tiene repetida.

persona(Persona):- %Generador de personas
  tiene(Persona, _, _).

figurita(Figurita):- %Generador de figuritas
  tiene(_, Figurita, _).

tieneEnPrimerosPaquetes(Persona, Figurita) :-
  tiene(Persona, Figurita, nroPaquete(Numero)),
  Numero =< 2.

listaDePersonas(ListaPersonas):-  %Preguntar sobre uso de list_to_set.
  findall(Persona, persona(Persona), ListaPersonasConRepetidos),
  list_to_set(ListaPersonasConRepetidos, ListaPersonas).

listaDePersonasConFigurita(Figurita, ListaPersonasConFigurita):-
  figurita(Figurita), 
  findall(Persona, tieneFigurita(Persona, Figurita), ListaPersonasConFiguritaConRepetidos),
  list_to_set(ListaPersonasConFiguritaConRepetidos, ListaPersonasConFigurita).

esRara(Figurita):-%Chequear inversibilidad
  figurita(Figurita),
  forall(tieneFigurita(Persona, Figurita), not(tieneEnPrimerosPaquetes(Persona, Figurita))).

esRara(Figurita):- 
  listaDePersonas(ListaPersonas),  
  listaDePersonasConFigurita(Figurita, ListaPersonasConFigurita),
  length(ListaPersonas, CantidadDePersonas),
  length(ListaPersonasConFigurita, CantidadDePersonasConFigurita),
  CantidadDePersonas/2 > CantidadDePersonasConFigurita,
  forall(persona(Persona), not(tieneRepetida(Persona, Figurita))).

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

atractivo(Figurita, Atractivo):- %%Para la imagen 4, el atractivo tira false, porque no hay personajes. Preguntar que se hace con este caso.
  imagen(Figurita, basica(ListaDePersonajes)),
  findall(Popularidad,   (member(Personaje, ListaDePersonajes), popularidad(Personaje, Popularidad)), ListaDePopularidades),
  sum_list(ListaDePopularidades, PopularidadTotal),
  Atractivo is PopularidadTotal.

atractivo(Figurita, Atractivo):-
  imagen(Figurita, rompecabezas(NumeroDePiezas,_)),
  NumeroDePiezas =< 2,
  Atractivo is 2.

atractivo(Figurita, Atractivo):-
  imagen(Figurita, rompecabezas(NumeroDePiezas,_)),
  NumeroDePiezas > 2,
  Atractivo is 0.

%Relacionar a una persona con la imagen más atractiva de las figuritas que tiene.

imagenMasAtractiva(Persona, Imagen):-
  findall(Atractivo, (tieneFigurita(Persona, Figurita), atractivo(Figurita, Atractivo)), ListaDeAtractivos),
  max_member(MayorAtractivo, ListaDeAtractivos),
  atractivo(FiguritaConImagenDeMayorAtractivo, MayorAtractivo),
  imagen(FiguritaConImagenDeMayorAtractivo, Imagen).

%Para una persona, dado un paquete con figuritas o un canje posible con otra persona (en el que se detalla las figuritas que entrega cada uno) saber qué tan
% interesante le resulta, lo que se calcula como la sumatoria del atractivo de las imágenes de las figuritas que recibe la persona y que no tenga, más un plus de 20 puntos
% si allí se incluye alguna figurita rara.

%paquete([figuritas])
%canje(dador, [recibidas], [entregadas])

%%    REVISAAAAAAAAAAAAAAAAAAAAR
interesante(Persona, paqueteDeFiguritas(Paquete), NivelDeInteres):-
  member(FiguritaRara, Paquete),
  esRara(FiguritaRara),
  findall(Atractivo, (member(Figurita, Paquete),  not(tieneFigurita(Persona, Figurita)), atractivo(Figurita, Atractivo)), ListaDeAtractivos),
  sum_list(ListaDeAtractivos, TotalAtractivos),  
  NivelDeInteres is TotalAtractivos + 20.


interesante(Persona, canje(_, FiguritasRecibidas, _), NivelDeInteres):-
  member(FiguritaRara, FiguritasRecibidas),
  esRara(FiguritaRara),
  findall(Atractivo, (member(Figurita, FiguritasRecibidas),  not(tieneFigurita(Persona, Figurita)), atractivo(Figurita, Atractivo)),ListaDeAtractivos),
  sum_list(ListaDeAtractivos, TotalAtractivos),
  NivelDeInteres is TotalAtractivos + 20.


interesante(Persona, paqueteDeFiguritas(Paquete), NivelDeInteres):-
  forall(member(Figurita, Paquete), not(esRara(Figurita))),
  findall(Atractivo, (member(Figurita, Paquete),  not(tieneFigurita(Persona, Figurita)),  atractivo(Figurita, Atractivo)), ListaDeAtractivos),
  sum_list(ListaDeAtractivos, NivelDeInteres).  


interesante(Persona, canje(_, FiguritasRecibidas, _), NivelDeInteres):-
  forall(member(Figurita, FiguritasRecibidas), not(esRara(Figurita))),
  findall(Atractivo, (member(Figurita, FiguritasRecibidas),  not(tieneFigurita(Persona, Figurita)), atractivo(Figurita, Atractivo)),ListaDeAtractivos),
  sum_list(ListaDeAtractivos, NivelDeInteres).


%Queremos hacer un análisis elemental sobre canjes posibles y paquetes nuevos, que consiste en ver si es válido, lo que implica que ambas personas tienen las figuritas que dicen dar en el caso de un canje, y %que las figuritas existen en el album en el caso de un paquete.

tieneFiguritas(Persona, Figuritas):- %No es inversible para el segundo parametro.
  persona(Persona), 
  forall(member(Figurita, Figuritas), tieneFigurita(Persona, Figurita)).

esValido(_, paquete(Figuritas)):-
  forall(member(Figurita, Figuritas), figurita(Figurita)).

esValido(Persona, canje(Dador, FiguritasRecibidas, FiguritasEntregadas)):-
  tieneFiguritas(Persona, FiguritasEntregadas),
  tieneFiguritas(Dador, FiguritasRecibidas).

%PUNTO 9

haceNegocio(_, canje(_, FiguritasRecibidas, FiguritasEntregadas)):-
  member(Figurita, FiguritasRecibidas),
  esValiosa(Figurita),
  forall(member(OtraFigurita, FiguritasEntregadas), not(esValiosa(OtraFigurita))).
  
%PUNTO 10 
/*
intentos de reducir una de las condiciones

leFaltaUna(Persona):-
  findall(Figurita, (figurita(Figurita), not(tieneFigurita(Persona, Figurita))), FiguritasFaltantes),
  length(FiguritasFaltantes, Cantidad),
  Cantidad is 1.

leFaltaUna(Persona):-
  findall(Figurita, (imagen(Figurita, rompecabezas(_,_)), not(tieneFigurita(Persona, Figurita))), FiguritasFaltantes),
  length(FiguritasFaltantes, Cantidad),
  Cantidad is 1.
*/
%- o bien ya consiguió todas las restantes figuritas del álbum,
faltaUrgencia(Persona, FiguritaFaltante):-
  figurita(FiguritaFaltante),
  not(tieneFigurita(Persona, FiguritaFaltante)),
  findall(Figurita, (figurita(Figurita), not(tieneFigurita(Persona, Figurita))), FiguritasFaltantes),
  length(FiguritasFaltantes, Cantidad),
  Cantidad is 1.

%- o bien forma parte de un mismo rompecabezas de otra figurita que sí consiguió.
faltaUrgencia(Persona, FiguritaFaltante):-
  figurita(FiguritaFaltante),
  imagen(FiguritaFaltante, rompecabezas(_,_)),
  not(tieneFigurita(Persona, FiguritaFaltante)),
  findall(Figurita, (imagen(Figurita, rompecabezas(_,_)), not(tieneFigurita(Persona, Figurita))), FiguritasFaltantes),
  length(FiguritasFaltantes, Cantidad),
  Cantidad is 1. 


%PUNTO 11
%canjes([canje])

/* esAmenaza(Persona, OtraPersona, Canjes):-
  persona(Persona),
  forall(
    member(Canje, Canjes), 
    haceNegocio(Persona, canje(OtraPersona, FiguritasRecibidas, FiguritasEntregadas))
    ). */

saleGanando(Persona, canje(OtraPersona, FiguritasRecibidas, FiguritasEntregadas)):-
  interesante(Persona, canje(Persona, FiguritasRecibidas, FiguritasEntregadas), NivelRecibidas), 
  interesante(OtraPersona, canje(OtraPersona, FiguritasEntregadas, FiguritasRecibidas), NivelDelOtro), 
  NivelRecibidas > NivelDelOtro.

esAmenaza(Persona, Canjes):-
  persona(Persona), 
  forall(member(Canje, Canjes),(haceNegocio(Persona, Canje), saleGanando(Persona, Canje))).

%hacer test para verificar es Amenaza

/*Encontrar los posibles canjes válidos que podría hacer una persona con otra para conseguir 
algunas figuritas, dando a cambio al menos una figurita que tenga repetida y teniendo en cuenta 
que la otra persona estaría dispuesta a hacer el canje según cuál (o cuáles) sean sus estilos de 
coleccionismo. Con que se verifique que la persona posea alguna de estos estilos es suficiente: 
a.  clasico: No tiene ninguna de las figuritas que recibiría 
b.  descartador: Sólo estaría entregando figuritas repetidas 
c.  cazafortunas: Alguna de las figuritas que recibiría es valiosa 
d.  urgido: Recibiría al menos una figurita que necesita con urgencia
*/

%BASE DE DATOS PARA PUNTO 12
estiloColeccionismo(juanchi, clasico).
estiloColeccionismo(flor, cazafortunas).
estiloColeccionismo(andy, descartador).
estiloColeccionismo(toto, urgido).

estiloColeccionismo(Persona, clasico, canje(_, FiguritasRecibidas, _)):-
  forall(member(FiguritaFalta, FiguritasRecibidas), not(tieneFigurita(Persona, FiguritaFalta))).

estiloColeccionismo(Persona, descartador, canje(_, FiguritasRecibidas, _)):-
  forall(member(FiguritaRepetida, FiguritasRecibidas), tieneRepetida(Persona, FiguritaRepetida)).

estiloColeccionismo(_, cazafortunas, canje(_, FiguritasRecibidas, _)):-
  member(FiguritaValiosa, FiguritasRecibidas),
  esValiosa(FiguritaValiosa).

estiloColeccionismo(Persona, urgido, canje(_, FiguritasRecibidas, _)):-
  member(FiguritaUrgente, FiguritasRecibidas),
  faltaUrgencia(Persona, FiguritaUrgente).

%-----------------------------------------------
estaDispuesta(Persona, Canje):-
  estiloColeccionismo(Persona, _, Canje).

canjeValido(Persona, OtraPersona, canje(Persona, FiguritasRecibidas, FiguritasEntregadas)):-
  findall(Figurita, tieneRepetida(Persona, FiguritaRepetida), FiguritasEntregadas),
  estaDispuesta(OtraPersona, canje(Persona, FiguritasRecibidas, FiguritasEntregadas)).

canjesValidos(Persona, OtraPersona, Canjes):-
  findall(Canje, canjeValido(Persona, OtraPersona, Canje), Canjes).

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
  tieneFigurita(juanchi, _).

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
  esValiosa(4). %Segun la consigna, habrai que etstear la figurita 4, pero si no tenemos en cuentr a juanchi como coleccionista, esta figurita NO es rara, por ende, NO es valiosa.

test('una figurita que no es rara ni su atractivo es mayor a 7 no es valiosa', fail):-
  esValiosa(5).

test('una figurita que su atractivo es mayor a 7 es valiosa', nondet):-
  esValiosa(1).

test('una paquete nuevo es valido si todas las figuritas que vienen en él estan en el album', nondet):-
  esValido(_, paquete([1,2,3,4,5])).

test('una paquete nuevo no es valido si una de las figuritas que vienen en él no esta el album', fail):-
  esValido(_, paquete([1,2,200,4])).

test('una paquete nuevo no es valido si algunas de las figuritas que vienen en él no estan el album', fail):-
  esValido(_, paquete([1,2,200,7, 10000])).

test('una canje es valido si todas las figuritas dadas y todas las figuritas recibidas estan en posesion de quienes aprticipan en el canje ', nondet):-
  esValido(andy, canje(flor, [5,7,2], [4,1,3])).

test('cuan interesante para Flor paq 1 figurita',set(X == [8])):-
  interesante(flor, paqueteDeFiguritas([1]), X).

test('cuan interesante para Toto paq 1 figurita',set(X == [0])):-
  interesante(toto, paqueteDeFiguritas([1]), X).

test('cuan interesante para Juanchi paq con 3,7,1 figurita', set(X == [43])):-
  interesante(juanchi, paqueteDeFiguritas([3,7,1]), X).

test('cuan interesante para Lala recibe canje de Flor la 2 y la 5 a cambio de la 1', set(X == [45])):-
  interesante(lala, canje(flor, [2, 5], [1]), X).

test('cuan interesante para Flor recibe canje de Lala la 1 a cambio de la 2 y 5', set(X == [8])):-
  interesante(flor, canje(lala, [1], [2, 5]), X).

test('pablito hace negocio canjeando la 1 por la 5 con lala', nondet):-
  haceNegocio(pablito, canje(lala, [1], [5])).

test('toto hace negocio canjeando la 2 por la 6 con pablito', fail):-
  haceNegocio(toto, canje(pablito, [6], [2])).

%test('Que figuritas necesita Andy con urgencia??', set(X==[9])):-
 % faltaUrgencia(andy, X).

test('Flor necesita con urgencia la 6??', nondet):-
  faltaUrgencia(flor, 6).

test('pablito si es amenaza'):-
    esAmenaza(pablito,[canje(bobby,[3],[1])]).

test('bobby es amenaza'):-
    esAmenaza(bobby, [canje(andy, [2,8], [7,5])]).

test('no deberia ser amenaza', fail):-
    esAmenaza(lala, [canje(flor, [5,7], [1,3])]).




%% Testeo de consultas que esperan que sean ciertas para individuos puntuales
test('unoEsMenorQueDos', nondet):-
  1 < 2.

%% Testeo de consultas que esperan que sean falsas para individuos puntuales
test('unoNoEsMayorQueDos', fail):-
  1 > 2.

%% Testeo de consultas existenciales con múltiples respuestas => inversibilidad
test('numerosQueEstanEntre1y3', set(X == [1, 2, 3])):-
  between(1, 3, X).


:- end_tests(tp).