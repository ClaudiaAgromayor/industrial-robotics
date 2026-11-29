MODULE ModPickPlace
    
    PERS tooldata tPinza:=[TRUE,[[0,0,480],[1,0,0,0]],[40,[0,0,150],[1,0,0,0],0,0,0]];

    CONST jointtarget jReposo:=[[0,0,0,0,30,0],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];

    ! Gripper pointing down. Finger tips 60 mm above the base of the cube.
    CONST robtarget pRecogerS:=[[1400,800,1100],[0,1,0,0],[0,0,0,0],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];
    CONST robtarget pRecoger:=[[1400,800,660],[0,1,0,0],[0,0,0,0],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];
    CONST robtarget pDejarS:=[[1400,-800,1100],[0,1,0,0],[0,0,0,0],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];
    ! The cube is released 5 mm above the table
    CONST robtarget pDejar:=[[1400,-800,665],[0,1,0,0],[0,0,0,0],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];

    PROC main()
        ConfJ\Off;
        ConfL\Off;
        SetDO doPinza,0;
        ! fine, not z100: the robot must stop here because the next line waits
        MoveAbsJ jReposo\NoEOffs,v2000,fine,tPinza;
        WaitDI diPiezaPreparada,1;

        ! Go to the cube with the gripper open
        MoveJ pRecogerS,v2000,z100,tPinza\WObj:=wobj0;
        MoveL pRecoger,v500,fine,tPinza\WObj:=wobj0;
        SetDO doPinza,1;
        WaitTime 0.5;

        ! Carry the cube
        MoveL pRecogerS,v800,z100,tPinza\WObj:=wobj0;
        MoveJ pDejarS,v2000,z100,tPinza\WObj:=wobj0;
        MoveL pDejar,v500,fine,tPinza\WObj:=wobj0;
        SetDO doPinza,0;
        WaitTime 0.5;

        ! Return to rest without the cube
        MoveL pDejarS,v800,z100,tPinza\WObj:=wobj0;
        MoveAbsJ jReposo\NoEOffs,v2000,fine,tPinza;
    ENDPROC
ENDMODULE