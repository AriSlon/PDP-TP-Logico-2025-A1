
%---------- MODELADO ----------
%figurita(numero, tipo)
%tipos: basica([personajes])
%       brillante(personaje)
%       rompecabezas(dibujo)


%coleccionista(nombre, [obtenidas(numero, como)])
%                                  como:  paquete(numero)
%                                         intercambio(persona)

%popularidad(personaje, puntaje)

%album([numeros figuritas])

%-------- BASE DE CONOCIMIENTOS DE COLECCIONISTAS --------
coleccionista(andy, [obtenidas(2, paquete(1)),
                    obtenidas(4, paquete(1)),
                    obtenidas(7, paquete(2)),
                    obtenidas(6, paquete(2)),
                    obtenidas(8, paquete(3)),
                    obtenidas(1, paquete(3)),
                    obtenidas(3, paquete(3)),
                    obtenidas(5, paquete(3)),
                    obtenidas(1, intercambio(flor))]).

coleccionista(flor, [obtenidas(5, paquete(1)),
                     obtenidas(5, paquete(2)),
                     obtenidas(4, intercambio(andy)),
                     obtenidas(7, intercambio(andy)),
                     obtenidas(2, intercambio(bobby))]).

coleccionista(bobby, [obtenidas(1, intercambio(flor)),
                     obtenidas(4, intercambio(flor)),
                     obtenidas(6, intercambio(flor)),
                     obtenidas(3, paquete(1)),
                     obtenidas(5, paquete(1)),
                     obtenidas(7, paquete(2))]).

coleccionista(lala, [obtenidas(3, paquete(1)),
                     obtenidas(7, paquete(1)), 
                     obtenidas(1, paquete(1)), 
                     obtenidas(5, intercambio(pablito))]).

coleccionista(pablito, [obtenidas(1, intercambio(lala)),
                        obtenidas(2, intercambio(toto))]).

coleccionista(toto, [obtenidas(1, paquete(1)),
                     obtenidas(6, intercambio(pablito))]).

coleccionista(juanchi, []).  

%hay una figurita 9 que no la tiene nadie

%---------- BASE DE CONOCIMIENTOS DE FIGURITAS --------
album([1,2,3,4,5,6,7,8,9]).

popularidad(kitty, 5).
popularidad(cinnamoroll, 4).
popularidad(badtzMaru, 2).
popularidad(keroppi, 3).
popularidad(pompompurin, 4).
popularidad(gudetama, 1).
popularidad(myMelody, 3).
popularidad(littleTwinStars, 2).
popularidad(kuromi, 5).

figurita(1, basica([kitty, keroppi])).
figurita(2, brillante(kitty)).
figurita(3, brillante(myMelody)).
figurita(4, basica([])).
figurita(5, rompecabezas(restaurante)).
figurita(6, rompecabezas(restaurante)).
figurita(7, rompecabezas(restaurante)).
figurita(8, basica([kitty, cinnamoroll, badtzMaru, keroppi, pompompurin, gudetama, myMelody, littleTwinStars, kuromi])).
figurita(9, basica([kitty])).
%figurita(10, rompecabezas(hola)).
%figurita(11, rompecabezas(hola)).

% --------- PREDICADOS ---------
figuritasDe(Persona, Obtenidas):-
    coleccionista(Persona, Lista),
    findall(Figurita, member(obtenidas(Figurita, _), Lista), Obtenidas).
    %sort(ListaFiguritas, Obtenidas). %comentar despyes

unaFiguritaDe(Persona, Obtenida):- %nueva funcion para cumplir con las correcciones
    coleccionista(Persona, Lista),
    member(obtenidas(Obtenida, _), Lista).

queFiguritasTieneRepetidas(Persona, Repetidas):-
    coleccionista(Persona, _),
    findall(Numero, tieneRepetida(Persona, Numero), Repetidas).
   /* findall(Numero, 
            (member(obtenidas(Numero, _), Lista), tieneRepetida(Lista, Numero), not(member(Numero, Repetidas))),
            Repetidas). %el set saca duplicados*/
    %sort(NumerosConDuplicados, Repetidas).  %CAMBIAR LO DEL SORT COMO EL PRIMERO (LISTO!)

/*esFiguritaRepetida(Persona, Numero):-
    queFiguritasTieneRepetidas(Persona, Repetidas),
    member(Numero, Repetidas).*/

tieneRepetida(Persona, Numero):-  %sacar sort (LISTO!)
    coleccionista(Persona, _),
    figurita(Numero, _),
    %figuritasDe(Persona, Lista),
    %sort(ListaFiguritas, ListaOrdenada), %ordena la lista para que los iguales queden juntos 
    findall(Numero, unaFiguritaDe(Persona, Numero), ListaNumero),
    length(ListaNumero, Cantidad),
    Cantidad > 1.

esRara(Numero):- %NO ES INVERSIBLE (LISTO!)
    figurita(Numero, _),
    forall(coleccionista(_, Lista),
        forall(member(obtenidas(Numero, paquete(PaqueteNum)), Lista), PaqueteNum > 2)). % verifica que nadie la haya conseguido en un paquete 1 o 2

esRara(Numero):-
    findall(Coleccionista, coleccionista(Coleccionista, _), Coleccionistas),
    findall(Coleccionista, (coleccionista(Coleccionista, _), unaFiguritaDe(Coleccionista, Numero)), ColeccionistasQueLaConsiguieron), %verifica que no se haya conseguido por intercambio
    length(ColeccionistasQueLaConsiguieron, CantidadConseguidos),
    length(Coleccionistas, CantidadTotal),
    CantidadConseguidos < CantidadTotal / 2, %verifica que menos de la mitad de los coleccionistas la tenga
    not(tieneRepetida(_, Numero)). 

esValiosa(Figurita):-
    esRara(Figurita). %si es rara es inversible no hay que ligar antes (LISTO!)
esValiosa(Figurita):-
    figurita(Figurita, Tipo),
    atractivo(Tipo, Nivel),
    Nivel > 7. 

atractivo(basica(Personajes), Nivel):-
    findall(PopPersonaje, (member(Personaje, Personajes), popularidad(Personaje, PopPersonaje)), ListaPopularidades),
    sumlist(ListaPopularidades, Nivel).
atractivo(brillante(Personaje), Nivel):-
    popularidad(Personaje, Popularidad),
    Nivel is Popularidad * 5.
atractivo(rompecabezas(Dibujo), 2):-
    cantidadPiezasRompecabezas(Dibujo, CantidadFiguritas),
    CantidadFiguritas =< 2.
atractivo(rompecabezas(Dibujo), 0):-  %entro a los dos, solo es si no cumple el anterior, hacer la misma logica que antes, abstraer en otro predicado (LISTO!)
    cantidadPiezasRompecabezas(Dibujo, CantidadFiguritas),
    CantidadFiguritas > 2.

cantidadPiezasRompecabezas(Dibujo, CantidadPiezas):-
    findall(Figurita, figurita(Figurita, rompecabezas(Dibujo)), ListaFiguritas),
    length(ListaFiguritas, CantidadPiezas).

figuritaMasAtractiva(Persona, Figurita):- 
    unaFiguritaDe(Persona, Figurita),
    atractivoDeFigurita(Figurita, Nivel), %armar predicado que nos de el valor sin tener que pasarle solo el tipo, que relacione figurita con atractivo (LISTO!)
    forall((unaFiguritaDe(Persona, OtraFigurita), 
            OtraFigurita \= Figurita,
            atractivoDeFigurita(OtraFigurita, NivelOtraFigurita)), %que quede mas claro en un predicado (LISTO!)
           Nivel >= NivelOtraFigurita).

atractivoDeFigurita(Figurita, Nivel):-
    figurita(Figurita, Tipo),
    atractivo(Tipo, Nivel).

canjeInteresante(Persona, ListaFiguritas, Puntaje):-
    coleccionista(Persona, _),
    findall(Nivel, 
            (member(Figurita, ListaFiguritas), atractivoDeFigurita(Figurita, Nivel), leFalta(Persona, Figurita)), 
            Niveles), %cambiar con nuevos predicados (LISTO!)
    sumlist(Niveles, TotalNiveles),
    member(FiguritaRara, ListaFiguritas), 
    esRara(FiguritaRara),
    Puntaje is TotalNiveles + 20. %20 si hay alguna, no por cada una (LISTO!)
canjeInteresante(Persona, ListaFiguritas, Puntaje):-
    coleccionista(Persona, _),
    findall(Nivel, 
            (member(Figurita, ListaFiguritas), atractivoDeFigurita(Figurita, Nivel), leFalta(Persona, Figurita)), 
            Niveles), 
    sumlist(Niveles, TotalNiveles),
    forall(member(FiguritaRara, ListaFiguritas), not(esRara(FiguritaRara))),
    Puntaje is TotalNiveles. %es solo totalniveles si no hay ninguna rara (LISTO!)

canjePosible(Persona1, intercambio(Persona2, ListaFiguritas1, ListaFiguritas2)) :- %cuando es un paquete no se deberia pasar una segunda persona (LISTO!)
    coleccionista(Persona1, _),
    coleccionista(Persona2, _),
    forall(member(Figurita, ListaFiguritas1), unaFiguritaDe(Persona1, Figurita)),
    forall(member(Figurita, ListaFiguritas2), unaFiguritaDe(Persona2, Figurita)).
    
canjePosible(_, paquete(ListaFiguritas)):-
    album(Album),
    forall(member(Figurita, ListaFiguritas), member(Figurita, Album)).

haceNegocio(_, canje(_, ListaFiguritas1, ListaFiguritas2)) :- %representar como arriba (ESTO NO CUMPLIRIA CONSIGNA, ES SOLO CANJE) - CAMBIE CANJE A FUNCTOR COMO ABAJO
    forall(member(Figurita, ListaFiguritas1), not(esValiosa(Figurita))), %deberia ser un forall y un not (LISTO!)
    member(Figurita, ListaFiguritas2),
    esValiosa(Figurita). 
   
leFalta(Persona, Figurita):-
    figurita(Figurita, _),
    not(unaFiguritaDe(Persona, Figurita)).
    
necesitaConUrgencia(Persona, Figurita):-
    leFalta(Persona, Figurita), %armar predicado inversible "le falta" (LISTO!)
    album(FiguritasAlbum),
    forall((member(FiguritaAlbum, FiguritasAlbum), FiguritaAlbum \= Figurita), 
           unaFiguritaDe(Persona, FiguritaAlbum)).
necesitaConUrgencia(Persona, Figurita):-
    figurita(Figurita, rompecabezas(_)),
    leFalta(Persona, Figurita),
    figurita(FiguritaRompecabezas, rompecabezas(_)),
    FiguritaRompecabezas \= Figurita, 
    unaFiguritaDe(Persona, FiguritaRompecabezas). %no es necesario findall ni forall (LISTO!)

esAmenaza(Persona, ListaCanjes):- %canje que sea un functor
    member(canje(Persona2, Lista1, Lista2), ListaCanjes), 
    haceNegocio(Persona, canje(Persona2, Lista1, Lista2)), %nos interesa solo si hay uno, hacer sin findall solo con consulta y sin el distinto a [] (LISTO!)
    saleGanando(Persona, canje(Persona2, Lista1, Lista2)).

saleGanando(Persona1, canje(Persona2, Lista1, Lista2)):- %que reciba el functor (LISTO!)
    canjeInteresante(Persona1, Lista2, Puntaje1),
    canjeInteresante(Persona2, Lista1, Puntaje2),
    Puntaje1 > Puntaje2.

subconjunto([], []).
subconjunto([X|Xs], [X|Sub]):-
    subconjunto(Xs, Sub).
subconjunto([_|Xs], Sub):-
    subconjunto(Xs, Sub).

posiblesCanjesValidos(Persona1, Persona2, Estilo, CanjesValidos):-
    figuritasDe(Persona2, Figuritas2),
    queFiguritasTieneRepetidas(Persona1, Repetidas),

    findall((Persona1, Persona2, ListaQueDa, ListaQueRecibe), %se podria hacer sin findall y con tab que de de a una
            (subconjunto(Repetidas, ListaQueDa),            
                ListaQueDa \= [],                           
                subconjunto(Figuritas2, ListaQueRecibe),
                ListaQueRecibe \= [],                       
                ListaQueDa \= ListaQueRecibe, 
                intersection(ListaQueDa, ListaQueRecibe, []), %hacer el reciproco (intersection(Lista1, Lista2, Interseccion)) (LISTO!)
                validoSegunEstilo(Persona2, Estilo, ListaQueDa, ListaQueRecibe)), %cambiar nombre de tiene estilo a algo validoSegunEstilo (LISTO!)
            CanjesValidosAux),
    list_to_set(CanjesValidosAux, CanjesValidos). %que no se haya encontrado dos veces el mismo canje (pasa cuando el que entrega tiene figuritas repetidas)

validoSegunEstilo(Persona, clasico, FiguritasQueDa, _) :-
    forall(member(F, FiguritasQueDa), leFalta(Persona, F)). %cambiar member, o hacer con not (LISTO!)

validoSegunEstilo(Persona, descartador, _ , FiguritasQueCambia) :- %ver nombres de variables, medio confuso (LISTO!)
    forall(member(F, FiguritasQueCambia), tieneRepetida(Persona, F)), %que repetidas devuelva una (LISTO!)  
    forall(findall(F, member(F, FiguritasQueCambia), FiguritaRepetida), length(FiguritaRepetida, 1)).  %esto hace que no se pueda entregar dos veces la misma figurita repetida en un canje (dejaria de tenerla directamente)

validoSegunEstilo(_, cazafortunas, _, FiguritasQueRecibe) :-
    member(F, FiguritasQueRecibe),
    esValiosa(F).

validoSegunEstilo(Persona, urgido, _, FiguritasQueRecibe) :-
    member(F, FiguritasQueRecibe), 
    necesitaConUrgencia(Persona, F).

:- begin_tests(tomi).
%---------- TESTS DE CANJES Y PAQUETES--------
% ¿Cuáles figuritas tiene Bobby?
test(bobby_tiene_las_figuritas_1_3_4_5_6_y_7, nondet) :-
    figuritasDe(bobby, F),
    sort(F, [1, 3, 4, 5, 6, 7]).

% ¿Cuáles figuritas tiene Lala?
test(lala_tiene_las_figuritas_1_3_5_y_7, nondet) :-
    figuritasDe(lala, F),
    sort(F, [1, 3, 5, 7]).

% ¿Juanchi tiene figuritas?
test(juanchi_no_tiene_figuritas, nondet) :-
    figuritasDe(juanchi, []).

% ¿Cuáles figuritas tiene repetidas Flor?
test(flor_solo_tiene_repetida_la_5, nondet) :-
    queFiguritasTieneRepetidas(flor, F),
    sort(F, [5]).

% ¿Andy tiene figuritas repetidas?
test(andy_tiene_figuritas_repetidas, nondet) :-
    queFiguritasTieneRepetidas(andy, _).

% ¿La figurita 8 es rara?
test(la_figurita_8_es_rara, nondet) :-
    esRara(8).

% ¿La figurita 1 es rara?
test(la_figurita_1_no_es_rara, nondet) :-
    not(esRara(1)).

%---------- TESTS DE IMAGENES Y PERSONAJES--------
% ¿Cuáles son las figuritas brillantes?
test(las_figuritas_brillantes_son_la_2_y_la_3, nondet) :-
    findall(N, figurita(N, brillante(_)), L),
    sort(L, [2,3]).

% ¿Hay alguna figurita básica?
test(hay_alguna_figurita_basica, nondet) :-
    figurita(_, basica(_)).

% ¿Cuáles son las figuritas que arman un rompecabezas de restaurante?
test(las_figuritas_del_rompecabezas_de_restaurante_son_5_6_7, nondet) :-
    findall(N, figurita(N, rompecabezas(restaurante)), L),
    sort(L, [5,6,7]).

% ¿Es valiosa la figurita 4?
test(la_figurita_4_es_valiosa, nondet) :- 
    esValiosa(4).

% ¿Es valiosa la figurita 5?
test(la_figurita_5_no_es_valiosa, nondet) :-
    not(esValiosa(5)).

% ¿Es valiosa la figurita 1?
test(la_figurita_1_es_valiosa, nondet) :-
    esValiosa(1).

%¿Cuál es la imagen más atractiva de las figuritas que tiene Lala?
test(la_imagen_mas_atractiva_de_lala_es_brillante_myMelody, nondet) :-
    figuritaMasAtractiva(lala, Figurita),
    figurita(Figurita, brillante(myMelody)).

%¿Cuán interesante es para Flor un paquete que contenga sólo la figurita 1?  
test(interesante_para_flor_un_paquete_con_solo_la_figurita_1, nondet) :-
    canjePosible(flor, paquete([1])),
    canjeInteresante(flor, [1], 8).

%¿Cuán interesante es para Toto un paquete que contenga sólo la figurita 1? 
test(interesante_para_toto_un_paquete_con_solo_la_figurita_1, nondet) :-
    canjePosible(flor, paquete([1])),
    canjeInteresante(toto, [1], 0).

%¿Cuán interesante es para Juanchi un paquete con las figuritas 3, 7 y 1? 
test(interesante_para_juanchi_un_paquete_con_3_7_y_1, nondet) :-
    canjePosible(flor, paquete([3, 7, 1])),
    canjeInteresante(juanchi, [3, 7, 1], 43).

%¿Cuán interesante es para Lala un canje en el que recibe de Flor la 2 y la 5 a cambio de la 1?
test(interesante_para_lala_un_canje_con_flor_2_y_5_a_cambio_de_1, nondet) :-
    canjePosible(lala, intercambio(flor, [1], [2,5])),
    canjeInteresante(lala, [2,5], 45).

%¿Cuán interesante es para Flor un canje en el que le da a Lala la 2 y la 5 a cambio de la 1?
test(interesante_para_flor_un_canje_con_lala_2_y_5_a_cambio_de_1, nondet) :-
    canjePosible(flor, intercambio(lala, [2,5], [1])),
    canjeInteresante(flor, [1], 8).

%---------- TESTS DE CAMBIO CAMBIO--------
%¿Pablito hace negocio canjeando la 1 por la 5 con Lala?
test(pablito_hace_negocio_canjeando_1_por_5_con_lala, nondet) :-
    haceNegocio(pablito, canje(lala, [5], [1])).

%¿Toto hace negocio canjeando la 2 por la 6 con Pablito?
test(toto_no_hace_negocio_canjeando_2_por_6_con_pablito, nondet) :-
    not(haceNegocio(toto, canje(pablito, [2], [6]))).

%¿Qué figuritas necesita con urgencia Andy?
test(andy_necesita_con_urgencia_la_figurita_9, nondet) :-
    necesitaConUrgencia(andy, 9).

%¿Flor necesita con urgencia la figurita 6?
test(flor_necesita_con_urgencia_la_figurita_6, nondet) :-
    necesitaConUrgencia(flor, 6).

%---------- TESTS DE PROFESIONALES DEL COLECCIONISMO --------
% Lala tiene un canje donde hace negocio y sale ganando
test(lala_es_amenaza_por_un_canje, nondet) :-
    esAmenaza(lala, [canje(flor, [7], [2,5])]).

% Flor tiene un canje donde hace negocio pero no sale ganando
test(flor_no_es_amenaza_si_no_sale_ganando, nondet) :-
    not(esAmenaza(flor, canje(lala, [2,5], [7]))).

% Persona con múltiples canjes, todos ganadores es amenaza
test(lala_es_amenaza_por_varios_canjes, nondet) :-
    esAmenaza(lala, [canje(flor, [7], [2,5]), canje(bobby, [3], [5])]).

% Persona con múltiples canjes pero ninguno da ganancia no es amenaza
test(lala_no_es_amenaza_si_alguno_no_gana, nondet) :-
    not(esAmenaza(lala, [canje(flor, [7], [1,5]), canje(toto, [1], [5])])).

% Flor puede intercambiar con toto la 5 por la 1, 5 por la 6 y 5 por la 1 y 6, con estilo clasico
test(flor_intercambia_con_toto_5_por_1_6_y_1y6_clasico, nondet) :-
    posiblesCanjesValidos(flor, toto, clasico, C),
    ResultadoEsperado = [ (flor, toto, [5], [1]), (flor, toto, [5], [6]), (flor, toto, [5], [1,6]) ],
    forall(member(F, C), member(F, ResultadoEsperado)),
    forall(member(F, ResultadoEsperado), member(F, C)).

% Flor puede intercambiar con andy solo la 5 por la 1 con estilo descartador
test(flor_intercambia_con_andy_5_por_1_descartador, nondet) :-
    posiblesCanjesValidos(flor, andy, descartador, [ (flor, andy, [5], [1]) ]).

% Andy puede intercambiar con toto la 1 con la 6 estilo cazafortunas 
test(casos_de_intercambio_de_andy_con_flor_cazafortunas, nondet) :-
    posiblesCanjesValidos(andy, toto, cazafortunas, [ (andy, toto, [1], [6]) ]).

% Nadie puede intercambiar con estilo urgido porque no hay figuritas repetidas que sean necesitadas con urgencia por nadie
test(andy_no_cambia_nada_con_flor_en_estilo_urgido, nondet) :-
     posiblesCanjesValidos(andy, flor, urgido, []).

:- end_tests(tomi).