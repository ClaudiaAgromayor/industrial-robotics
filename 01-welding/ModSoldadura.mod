MODULE ModSoldadura
    CONST jointtarget jReposo:=[[0,0,0,0,30,0],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];

    ! 1 = sólo juego 1 (Mostrar 1); 2 = juego 1 + juego 2 (Mostrar 2)
    CONST num ESCENARIO:=2;

    ! Inclinación de la antorcha (180 = vertical, 135 = 45 grados)
    CONST num INCLINACION:=135;
    ! Aproximación y salida a lo largo del eje de la antorcha (mm)
    CONST num DIST_APROX:=150;
    ! Subida vertical sobre el punto de aproximación para no cruzar las piezas (mm)
    CONST num ALTURA_SEGURA:=400;
    ! Separación de la punta respecto a la esquina (mm), para que el rastreo se vea
    CONST num SEPARACION:=3;
    CONST speeddata vSoldadura:=[50,500,5000,1000];

    PROC main()
        ConfJ\Off;
        ConfL\Off;
        SetDO doSoldar,0;
        MoveAbsJ jReposo\NoEOffs,v1000,z50,tAntorcha;
        SoldarJuego wobjJuego1;
        IF ESCENARIO=2 THEN
            MoveAbsJ jReposo\NoEOffs,v1000,z50,tAntorcha;
            SoldarJuego wobjJuego2;
        ENDIF
        MoveAbsJ jReposo\NoEOffs,v1000,fine,tAntorcha;
    ENDPROC

    PROC SoldarJuego(PERS wobjdata wo)
        CordonRecto wo;
        CordonCurvo wo;
    ENDPROC

    ! Cordón 1: recto en L, 3 puntos no alineados
    PROC CordonRecto(PERS wobjdata wo)
        VAR robtarget a1;
        VAR robtarget a2;
        VAR robtarget a3;

        a1:=PuntoCordon(200,100,150,180);
        a2:=PuntoCordon(80,100,150,135);
        a3:=PuntoCordon(80,240,150,90);
        Acercar a1,wo;
        SetDO doSoldar,1;
        MoveL a2,vSoldadura,z5,tAntorcha\WObj:=wo;
        MoveL a3,vSoldadura,fine,tAntorcha\WObj:=wo;
        SetDO doSoldar,0;
        Alejar a3,wo;
    ENDPROC

    ! Cordón 2: tramo recto + semicircunferencia
    PROC CordonCurvo(PERS wobjdata wo)
        VAR robtarget b1;
        VAR robtarget b2;
        VAR robtarget b3;
        VAR robtarget b4;

        b1:=PuntoCordon(240,300,150,0);
        b2:=PuntoCordon(320,300,150,0);
        b3:=PuntoCordon(420,200,150,-90);
        b4:=PuntoCordon(320,100,150,-180);
        Acercar b1,wo;
        SetDO doSoldar,1;
        MoveL b2,vSoldadura,z5,tAntorcha\WObj:=wo;
        MoveC b3,b4,vSoldadura,fine,tAntorcha\WObj:=wo;
        SetDO doSoldar,0;
        Alejar b4,wo;
    ENDPROC

    ! Llega al punto p desde arriba: punto alto -> aproximación -> p
    PROC Acercar(robtarget p,PERS wobjdata wo)
        VAR robtarget ap;

        ap:=RelTool(p,0,0,-DIST_APROX);
        MoveJ Offs(ap,0,0,ALTURA_SEGURA),v1000,z50,tAntorcha\WObj:=wo;
        MoveL ap,v500,z10,tAntorcha\WObj:=wo;
        MoveL p,v200,fine,tAntorcha\WObj:=wo;
    ENDPROC

    ! Sale del punto p hacia arriba: p -> aproximación -> punto alto
    PROC Alejar(robtarget p,PERS wobjdata wo)
        VAR robtarget ap;

        ap:=RelTool(p,0,0,-DIST_APROX);
        MoveL ap,v500,z10,tAntorcha\WObj:=wo;
        MoveL Offs(ap,0,0,ALTURA_SEGURA),v1000,z50,tAntorcha\WObj:=wo;
    ENDPROC

    ! Punto del cordón en coordenadas del objeto de trabajo.
    ! rumbo = dirección de avance en grados; la antorcha apunta a la esquina a 45 grados.
    ! La punta queda SEPARACION mm fuera de la esquina, a lo largo del eje de la antorcha.
    FUNC robtarget PuntoCordon(num x,num y,num z,num rumbo)
        VAR robtarget p:=[[0,0,0],[1,0,0,0],[0,0,0,0],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];

        p.trans:=[x,y,z];
        p.rot:=OrientZYX(rumbo,0,INCLINACION);
        RETURN RelTool(p,0,0,-SEPARACION);
    ENDFUNC
ENDMODULE