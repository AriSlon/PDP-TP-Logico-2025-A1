%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Base de conocimientos 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Estructura de los hechos: tiene(persona, nroFigurita, paquete(nroPaquete)) | tiene(persona, nroFigurita, intercambio(quienSeLoDio))

coleccionista(andy).
coleccionista(flor).
coleccionista(bobby).
coleccionista(lala).
coleccionista(pablito).
coleccionista(toto).
coleccionista(juanchi).

figurita(1).
figurita(2).
figurita(3).
figurita(4).
figurita(5).
figurita(6).
figurita(7).
figurita(8).
figurita(9).

tiene(andy, 2, nroPaquete(1)).
tiene(andy, 4, nroPaquete(1)).
tiene(andy, 6, nroPaquete(2)).
tiene(andy, 7, nroPaquete(2)).
tiene(andy, 8, nroPaquete(2)).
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

tieneEnPrimerosPaquetes(Persona, Figurita, PrimerosPaquetes) :-
  tiene(Persona, Figurita, nroPaquete(Numero)),
  Numero =< PrimerosPaquetes.

listaDePersonas(ListaPersonas):-  
  findall(Persona, coleccionista(Persona), ListaPersonas).
  %list_to_set(ListaPersonasConRepetidos, ListaPersonas).

listaDePersonasConFigurita(Figurita, ListaPersonasConFigurita):- %Preguntar sobre uso de list_to_set.
  figurita(Figurita), 
  findall(Persona, tieneFigurita(Persona, Figurita), ListaPersonasConFiguritaConRepetidos),
  list_to_set(ListaPersonasConFiguritaConRepetidos, ListaPersonasConFigurita).

esRara(Figurita):-%Chequear inversibilidad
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

% VER SI SE PUEDEN UNIFICAR LAS 2 DE ROMPECABEZAS.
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
  coleccionista(Persona),
  findall(Atractivo, (tieneFigurita(Persona, Figurita), atractivo(Figurita, Atractivo)), ListaDeAtractivos),
  max_member(MayorAtractivo, ListaDeAtractivos),
  atractivo(FiguritaConImagenDeMayorAtractivo, MayorAtractivo),
  imagen(FiguritaConImagenDeMayorAtractivo, Imagen).

%Para una persona, dado un paquete con figuritas o un canje posible con otra persona (en el que se detalla las figuritas que entrega cada uno) saber qué tan
% interesante le resulta, lo que se calcula como (1) la sumatoria del atractivo de las imágenes de las figuritas que recibe la persona y que no tenga, (2) más un plus de 20 
%puntos si allí se incluye alguna figurita rara.

%paquete([figuritas])
%canje(dador, [recibidas], [entregadas])

%%    REVISAAAAAAAAAAAAAAAAAAAAR - ANDA BIEEEEEEEEEEEEEEEEEEEEEEEEEEEEN
cuanInteresanteEs(Persona, paqueteDeFiguritas(Paquete), NivelDeInteres):-
  coleccionista(Persona),
  nivelDeInteres(Persona, Paquete, NivelDeInteres).

cuanInteresanteEs(Persona, canje(_, FiguritasRecibidas, _), NivelDeInteres):-
  coleccionista(Persona),
  nivelDeInteres(Persona, FiguritasRecibidas, NivelDeInteres).

%2. más un plus de 20 puntos si allí se incluye alguna figurita rara.
nivelDeInteres(Persona, Figuritas, NivelDeInteres):-
  member(FiguritaRara, Figuritas),
  esRara(FiguritaRara),
  findall(Atractivo, (member(Figurita, Figuritas),  not(tieneFigurita(Persona, Figurita)), atractivo(Figurita, Atractivo)), ListaDeAtractivos),
  sum_list(ListaDeAtractivos, TotalAtractivos),  
  NivelDeInteres is TotalAtractivos + 20.

%1. la sumatoria del atractivo de las imágenes de las figuritas que recibe la persona y que no tenga
nivelDeInteres(Persona, Figuritas, NivelDeInteres):-
  forall(member(Figurita, Figuritas), not(esRara(Figurita))),
  findall(Atractivo, (member(Figurita, Figuritas),  not(tieneFigurita(Persona, Figurita)), atractivo(Figurita, Atractivo)), ListaDeAtractivos),
  sum_list(ListaDeAtractivos, NivelDeInteres).  

%Queremos hacer un análisis elemental sobre canjes posibles y paquetes nuevos, que consiste en ver si es válido, lo que implica que ambas personas tienen las figuritas que dicen dar en el caso de un canje, y %que las figuritas existen en el album en el caso de un paquete.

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
  
/*
Saber si una persona necesita con urgencia una figurita, lo cual se cumple si le falta esa figurita y…
- o bien ya consiguió todas las restantes figuritas del álbum,
- o bien forma parte de un mismo rompecabezas de otra figurita que sí consiguió.
*/

necesitaConUrgencia(Persona, FiguritaFaltante):-
  figurita(FiguritaFaltante),
  coleccionista(Persona),
  not(tieneFigurita(Persona, FiguritaFaltante)),
  forall((figurita(OtraFigurita), FiguritaFaltante \= OtraFigurita), tieneFigurita(Persona, OtraFigurita)).

%- o bien forma parte de un mismo rompecabezas de otra figurita que sí consiguió.
%imagen(numeroFigurita, rompecabezas(nroPiezas, imagenQueForma))

necesitaConUrgencia(Persona, FiguritaFaltante):-
  figurita(FiguritaFaltante),
  coleccionista(Persona),
  not(tieneFigurita(Persona, FiguritaFaltante)),
  imagen(FiguritaFaltante, rompecabezas(_, ImagenQueForma)),
  imagen(OtraFigurita, rompecabezas(_, ImagenQueForma)),
  tieneFigurita(Persona, OtraFigurita),
  FiguritaFaltante \=  OtraFigurita.



%PUNTO 11
%canjes([canje])


/* esAmenaza(Persona, OtraPersona, Canjes):-
  persona(Persona),
  forall(
    member(Canje, Canjes), 
    haceNegocio(Persona, canje(OtraPersona, FiguritasRecibidas, FiguritasEntregadas))
    ). */


saleGanando(Persona, canje(OtraPersona, FiguritasRecibidas, FiguritasEntregadas)):-
  cuanInteresanteEs(Persona, canje(OtraPersona, FiguritasRecibidas, FiguritasEntregadas), NivelRecibidas), 
  cuanInteresanteEs(OtraPersona, canje(Persona, FiguritasEntregadas, FiguritasRecibidas), NivelDelOtro), 
  NivelRecibidas > NivelDelOtro.

%Saber si una persona es una amenaza, que será cierto si dado un conjunto de canjes hace 
%negocio con alguno de ellos y además en todos estos canjes sale ganando, porque fue más 
%interesante lo que obtuvo que lo que dio a cambio.

esAmenaza(Persona, Canjes):-
  coleccionista(Persona), 
  member(Canje, Canjes),
  haceNegocio(Persona, Canje),
  forall(member(OtroCanje, Canjes), saleGanando(Persona, OtroCanje)).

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
tieneEstilo(juanchi, clasico).
tieneEstilo(flor, cazafortunas).
tieneEstilo(andy, descartador).
tieneEstilo(toto, urgido).

estiloColeccionismo(Persona, clasico, canje(_, FiguritasRecibidas, _)):-
  forall(member(FiguritaFalta, FiguritasRecibidas), not(tieneFigurita(Persona, FiguritaFalta))).

estiloColeccionismo(Persona, descartador, canje(_, FiguritasRecibidas, _)):-
  forall(member(FiguritaRepetida, FiguritasRecibidas), tieneRepetida(Persona, FiguritaRepetida)).

/*
Yo entiendo que estiloColeccionismo en la opcion de descartador se haria en base a las figuritas que 
entrega, no a las que recibe.

estiloColeccionismo(Persona, descartador, canje(_, FiguritasRecibidas, figuritasEntregadas)):-
  forall(member(FiguritaRepetida, figuritasEntregadas), tieneRepetida(Persona, figuritasEntregadas)).

*/

estiloColeccionismo(_, cazafortunas, canje(_, FiguritasRecibidas, _)):-
  member(FiguritaValiosa, FiguritasRecibidas),
  esValiosa(FiguritaValiosa).

estiloColeccionismo(Persona, urgido, canje(_, FiguritasRecibidas, _)):-
  member(FiguritaUrgente, FiguritasRecibidas),
  necesitaConUrgencia(Persona, FiguritaUrgente).

%-----------------------------------------------

%Encontrar los posibles canjes Válidos, tal que (1) la persona de a cambio al menos 1 figurita que tenga repetida
% y (2) que la persona cumpla con alguno de los estilos de coleccionismo

%2. la persona debe cumplir con alguno de los estilos de coleccionismo.
estaDispuesta(Persona, Canje):-
  estiloColeccionismo(Persona, _, Canje).

% 1. La persona debe entregar al menos 1 figurita repetida
%%creo que canjeValido2 se acerca mas a lo que pide la consigna 
%ya que verifica con que al menos tenga 1 repetida
canjeValido2(Persona, OtraPersona, canje(Persona, FiguritasRecibidas, FiguritasEntregadas)):-
  member(AlgunaRepetida,FiguritasEntregadas),
  tieneRepetida(Persona, AlgunaRepetida),
  estaDispuesta(OtraPersona, canje(OtraPersona, FiguritasRecibidas, FiguritasEntregadas)).

%creo que esta funcion esta un poco hardcodeada y pierde un poco de expresividad 
canjeValido(Persona, OtraPersona, canje(OtraPersona, FiguritasRecibidas, FiguritasEntregadas)):-
  member(FiguritaRepetida, FiguritasEntregadas),
  tieneRepetida(Persona, FiguritaRepetida),
  estaDispuesta(OtraPersona, canje(OtraPersona, FiguritasRecibidas, FiguritasEntregadas)).

canjesValidos(Persona, OtraPersona, Canjes):-
  coleccionista(Persona),
  coleccionista(OtraPersona),
  findall(Canje, canjeValido(Persona, OtraPersona, Canje), Canjes).

%canjesValidosAri(Persona, Canjes):-
 % findall(Canje, (member(Canje, Canjes), canjeValido(Persona, OtraPersona, Canje), Canjes).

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

test('una figurita es rara si nadie la consiguió en los primeros 2 paquetes que abrió', nondet):-
  esRara(8).

test('una figurita es rara si menos de la mitad de las personas que coleccionan las figuritas la consiguieron y nadie la tiene repetida', nondet):-
  esRara(2).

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

test('una paquete nuevo es valido si todas las figuritas que vienen en él estan en el album', nondet):-
  esValido(_, paquete([1,2,3,4,5])).

test('una paquete nuevo no es valido si una de las figuritas que vienen en él no esta el album', fail):-
  esValido(_, paquete([1,2,200,4])).

test('una paquete nuevo no es valido si algunas de las figuritas que vienen en él no estan el album', fail):-
  esValido(_, paquete([1,2,200,7,10000])).

test('una canje es valido si todas las figuritas dadas y todas las figuritas recibidas estan en posesion de quienes participan en el canje ', nondet):-
  esValido(andy, canje(flor, [5,7,2], [4,1,3])).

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

test('pablito hace negocio canjeando la 1 por la 5 con lala', nondet):-
  haceNegocio(pablito, canje(lala, [1], [5])).

test('toto hace negocio canjeando la 2 por la 6 con pablito', fail):-
  haceNegocio(toto, canje(pablito, [6], [2])).

test('que figuritas necesita con urgencia auna persona que tiene de la 1 a la 8?', set(X==[9])):-
  necesitaConUrgencia(andy, X).

test('una persona necesita con urgencia una figurita si forma parte de un mismo rompecabezas de otra figurita que sí consiguió.', nondet):-
  necesitaConUrgencia(flor, 6).

test('una persona es una amenaza si hace negocio con alguno de ellos y en todos los canjes sale ganando', nondet):-
  esAmenaza(flor, [canje(andy, [3], [5]), canje(bobby, [1], [5]), canje(lala, [3], [4])]).

test('Andy no es amenaza si no hace negocio en ninguno y en todos los canjes sale ganando', fail) :-
  esAmenaza(andy, [canje(flor, [2], [1]), canje(bobby, [3,5], [4]), canje(lala, [6,7], [8])]).

test('Bobby no es amenaza si no sale ganando en todos los canjes', fail) :-
  esAmenaza(bobby, [canje(andy, [1], [3]), canje(lala, [3,5], [4])]).

test('Pablito no es amenaza con canjes donde no hace negocio', fail) :-
  esAmenaza(pablito, [canje(andy, [1], [1]), canje(flor, [5], [1])]).
/*
  estos test estan comentados porque tenemos dudas respecto a la funcionalidad de algunas funciones 
  respecto a si se van a modificar o no
  
test('Juanchi esta dispuesto a cambiar con Andy la figurita 1 por la 9', nondet):-
  estaDispuesta(juanchi, canje(andy, [1],[9])).

test('Juanchi esta dispuesto a cambiar con Andy la figurita 3 por la 9', fail):-
  estaDispuesta(juanchi, canje(andy, [3],[9])).

test('Andy esta dispuesto a cambiar con Juanchi la figurita 4 por la 3', fail):-
  estaDispuesta(andy, canje(juanchi, [4],[3])).
*/
test('Bobby esta dispuesto a entregarle las figuritas 3 y 4 a pablito a cambio de la figurita 1', fail):-
  canjeValido2(bobby, pablito, canje(bobby,[3,4] ,[1])).

/*

canjeValido2(Persona,OtraPersona,canje(Persona, FiguritasRecibidas,FiguritasEntregadas)).

*/
/*
test('pablito no es amenaza', fail):-
  esAmenaza(pablito,[canje(bobby,[3],[1])]).

test('bobby si es amenaza', nondet):-
  esAmenaza(bobby, [canje(andy, [2,8], [7,5])]).

test('lala no es amenaza', fail):-
  esAmenaza(lala, [canje(flor, [5,7], [1,3])]).

test('toto no es amenaza', fail):-
  esAmenaza(toto,[canje(flor, [5],[1])]).

*/



:- end_tests(tp).

