MODULE ModPickPlace2Cintas
    ! Robot IRB 6700-200/2.60. Escenario 4, tarea T_ROB1.
    ! tPinza está en CalibData (Sincronizar con RAPID)

    CONST jointtarget jReposo:=[[0,0,0,0,30,0],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];
    ! Punto de paso por delante del robot para que no gire por encima
    CONST jointtarget jPaso:=[[-20,0,20,0,70,0],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];

    ! Dedos cerrando en la dirección Y del mundo, paralelos a los topes.
    ! Puntas de los dedos 60 mm por encima de la base del cubo.
    CONST robtarget pRecS:=[[1200,1250,900],[0,0.707106781,0.707106781,0],[0,0,0,0],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];
    CONST robtarget pRec:=[[1200,1250,460],[0,0.707106781,0.707106781,0],[0,0,0,0],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];

    ! Dejada al principio de la cinta de salida, 5 mm por encima de la superficie
    CONST robtarget pDejarS:=[[200,-1250,900],[0,0.707106781,0.707106781,0],[0,0,0,0],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];
    CONST robtarget pDejar:=[[200,-1250,465],[0,0.707106781,0.707106781,0],[0,0,0,0],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];

    PROC main()
        ConfJ\Off;
        ConfL\Off;
        SetDO doPinzaCintas,0;
        MoveAbsJ jReposo\NoEOffs,v2000,fine,tPinza;
        WaitDI diCajaPreparada,1;

        ! Ir a coger el cubo con la pinza abierta
        MoveJ pRecS,v2000,z100,tPinza\WObj:=wobj0;
        MoveL pRec,v500,fine,tPinza\WObj:=wobj0;
        SetDO doPinzaCintas,1;
        WaitTime 0.5;
        ! Subida vertical: el cubo supera el tope (z = 550) antes de moverse
        MoveL pRecS,v800,fine,tPinza\WObj:=wobj0;
        ! Punto de paso por delante: evita que el brazo gire por encima
        MoveAbsJ jPaso\NoEOffs,v2000,z100,tPinza;

        ! Dejar el cubo en la cinta de salida
        MoveJ pDejarS,v2000,z100,tPinza\WObj:=wobj0;
        MoveL pDejar,v500,fine,tPinza\WObj:=wobj0;
        SetDO doPinzaCintas,0;
        WaitTime 0.5;
        MoveL pDejarS,v800,fine,tPinza\WObj:=wobj0;
    ENDPROC
ENDMODULE