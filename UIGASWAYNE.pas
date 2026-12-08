unit UIGASWAYNE;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, SvcMgr, Dialogs,
  IniFiles, ScktComp, ULIBGRAL, uLkJSON, CRCs, Variants, ExtCtrls, OoMisc,
  AdPort, IdHashMessageDigest, IdHash, ActiveX, ComObj, LbCipher, LbString,
  ULIBLICENCIAS;

type
  TSQLWReader = class(TService)
    ServerSocket1: TServerSocket;
    pSerial: TApdComPort;
    Timer1: TTimer;
    procedure ServiceExecute(Sender: TService);
    procedure ServerSocket1ClientRead(Sender: TObject;
      Socket: TCustomWinSocket);
    procedure pSerialTriggerAvail(CP: TObject; Count: Word);
    procedure Timer1Timer(Sender: TObject);
  private
    { Private declarations }
    UltimoFlujo: string;         // ultimo FLUSTD o FLUACT aplicado
    HoraUltimoFlujo: TDateTime;
    LineaBuff,
    WayneFusion,
    WayneFusionV3,
    MapeoFusion,
    AjusteWayne,
    InicializaWayne,
    TierLavelWayne,
    ModoPrecioWayne,
    WayneValidaImporteDespacho:string;
    Con_Precio,
    Con_DigitoAjuste,
    DigitoAjusteVol,
    DigitoAjustePreset:Integer;
    SwComandoN,
    FinLinea:Boolean;
    LineaTimer,
    UltimaLineaTimer,
    SoportaSeleccionProducto,
    Linea:string;
    ContEspera,
    ContEsperaN,
    ContEsperaPaso2,
    ContEsperaPaso5,
    ContEsperaPaso6,
    StEsperaPaso3,
    ContEsperaPaso3,
    ContPaso3,NumPaso,
    PosProceso,
    PosicionDispenActual,
    PrecioCombActual,
    ContPrecioFisico,
    ContPrecioCambio,
    PrecioFisicoProc,
    PrecioCambioProc,
    PosicionCargaActual,
    PosicionCargaActual2,
    ContadorAlarma,
    ContadorTot,
    ContadorTotPos,
    DecimalesPresetWayne,
    DecimalesPresetWayneLitros,
    SnPosCarga              :integer;
    SwReinicio,SwBcc:Boolean;
    SnImporte,
    SnLitros                :real;
    ConfAdic:String;
    TipoClb:String;
    SwTipoClb5:Boolean;
    TAdic31   :array[1..32] of real;
    function CRC16(Data: string): string;
  public
    { Public declarations }
    ListaLog:TStringList;
    ListaLogPetRes:TStringList;
    ListaCmnd :TStrings;
    rutaLog:string;
    confPos:string;
    licencia:string;
    GSentinelKey:string;
    detenido:Boolean;
    estado:Integer;
    LinCmnd      :string;
    CharCmnd     :char;
    SwEsperaRsp  :boolean;
    ContEsperaRsp:integer;
    FolioCmnd   :integer;
    ListaComandos:TStringList;
    horaLog:TDateTime;
    minutosLog:Integer;
    function GetServiceController: TServiceController; override;
    procedure AgregaLogPetRes(lin: string);
    procedure Responder(socket:TCustomWinSocket;resp:string);
    function Inicializar(msj: string): string;
    procedure LiberaInicializacion;
    function IniciaPSerial(datosPuerto:string): string;
    function AgregaPosCarga(posiciones: TlkJSONbase): string;
    function IniciaPrecios(msj: string): string;
    function Login(mensaje: string): string;
    function Logout: string;
    function MD5(const usuario: string): string;
    function ValidaCifra(xvalor:real;xenteros,xdecimales:byte):string;
    function PrecioFusion(xprecio:real):string;
    function FechaHoraExtToStr(FechaHora:TDateTime):String;
    procedure ComandoConsola(ss:string);
    function CalculaBCC(ss:string):char;
    procedure IniciarPrecios;
    procedure AgregaLog(lin:string);
    function XorChar(c1,c2:char):char;
    function EjecutaComando(xCmnd:string):integer;
    function AutorizarVenta(msj: string): string;
    function DetenerVenta(msj: string): string;
    function ReanudarVenta(msj: string): string;
    function ActivaModoPrepago(msj:string): string;
    function DesactivaModoPrepago(msj:string): string;
    function Bloquear(msj: string): string;
    function Desbloquear(msj: string): string;
    function FinVenta(msj: string): string;
    function TransaccionPosCarga(msj: string): string;
    function EstadoPosiciones(msj: string): string;
    function TotalesBomba(msj: string): string;
    function Detener: string;
    function Iniciar: string;
    function Shutdown: string;
    function Terminar: string;
    function ObtenerEstado: string;
    function GuardarLog:string;
    procedure RegistraUltimoFlujo(const comando, respuesta: string);
    function GuardarLogPetRes:string;
    function RespuestaComando(msj: string): string;
    function ObtenerLog(r: Integer): string;
    function ObtenerLogPetRes(r: Integer): string;
    function ResultadoComando(xFolio:integer):string;
    procedure ProcesaLinea;
    procedure MapeaPosicion(xpos:integer);
    function CombustibleEnPosicion(xpos,xposcarga:integer):integer;
    function PosicionDeCombustible(xpos,xcomb:integer):integer;
    procedure EnviaPreset(xcomb:integer;var rsp:string);
    function MangueraEnPosicion(xpos,xposcarga:integer):integer;
    procedure GuardaLogComandos;
    function NoElemStrEnter(xstr:string):word;
    function ExtraeElemStrEnter(xstr:string;ind:word):string;
    function FluStd(msj: string):string;
    function FluMin:string;
    function FluAct(msj: string):string;
    procedure CargaFlujoBase(const texto: string);
    procedure GuardaFlujoBase;
    function ArmaPreset(xpos:integer;ximporte,xlitros:real;xcomb:integer):string;
    procedure EncolaComando(ss:string);
    procedure IniciaEspecial(xpos:integer;xvalor:real);
    function DecimalesPerdidosPreset(xpos:integer):integer;
    procedure EnviaEspecial(xpos:integer);
    procedure TerminaEspecial(xpos:integer;xok:boolean);
    procedure ProcesaEspecial(xpos:integer);
    function AtiendeOCCFlujo(xcmnd:integer;var rsp:string):boolean;
    function IniciaPresetVehiculo(xpos,xcomb,xflujo:integer;xpesos,xlitros:real):string;
    procedure CancelaPresetVehiculo(xpos:integer);
    procedure ProcesaPresetVehiculo(xpos:integer);
    procedure ProcesaFluAct(xpos:integer);
    procedure ProcesaFluStd;
    function CodigoProtecciones(const valores: string):integer;
    procedure ProcesaProtecciones;
    procedure ProcesaFlujos;
  end;

type
     tiposcarga = record
       estatus  :integer;
       descestat:string[20];
       importe,
       importeant,
       volumen,
       precio   :real;
       isla,
       PosDispActual:integer;
       estatusrsp,
       estatusant:integer;
       NoComb   :integer;
       TComb    :array[1..4] of integer;
       TPos     :array[1..4] of integer;
       TPrec    :array[1..4] of integer;
       TDiga    :array[1..4] of integer;
       TDigvol  :array[1..4] of integer;
       TDigpreset:array[1..4] of integer;
       TMang     :array[1..4] of integer;
       TotalLitros:array[1..4] of real;
       TotalLtsAnt:array[1..4] of real;
       SwCargaTotales:array[1..4] of boolean;
       RefrescaEnllavados,
       SwDesp,SwPrec,
       SwCargaLectura,
       SwMapea,
       Sw3virtual,
       SwCargando,
       swAvanzoVenta,
       SwActivo,
       SwParado,
       SwDesHabilitado,
       SwOCC,SwCmndB,
       SwPidiendoTotales,
       SwFINV,
       LogPresetEsp       :boolean;
       Mensaje :string[12];
       ValorMapeo :string[10];
       ModoOpera:string[8];
       Mapa     :string[4];
       SwAdic,
       ContAdic:Integer;

       ContDetenido:integer;
       ContOcc,
       TipoPago,
       FinVenta:integer;

       Hora,
       HoraSw3  :TDateTime;

       swarosmag:boolean;
       aros_vehi:integer;
       swarosmag_stop:boolean;
       importe_aros:real;
       HoraOcc:TDateTime;
       CombActual:Integer;
       MangActual:Integer;
       esDiesel:Boolean;

       // ---- Preset especial TipoClb=5 (se envia y se cancela su autorizacion) ----
       EspPaso,              // 0 libre, 1 enviado espera autorizacion, 2 cancelado espera liberacion
       EspResultado,         // 0 sin resultado, 1 aplicado, 2 error
       EspIntentos:Integer;
       EspCancela:Boolean;   // preset especial interrumpido: se cancela con el siguiente estatus
       EspValor:real;
       EspHora,
       EspHoraCmnd:TDateTime;

       // ---- Flujo TipoClb=5 (FLUACT) ----
       FluAct:Boolean;
       FluActPendiente,
       FluActConfigurado:array[1..3] of Boolean;
       FluActMang,
       FluActIntentos:Integer;

       // ---- Flujo por Vehiculo ----
       swflujovehiculo:Boolean;
       flujovehiculo,
       PasoPresetVehiculo,
       MangPresetVehiculo,
       CombPresetVehiculo,
       IntentosPresetVehiculo:Integer;
       PesosPresetVehiculo,
       LitrosPresetVehiculo,
       ValorFlujoOriginal:real;
       HoraPresetVehiculo,
       HoraCmndVehiculo:TDateTime;
     end;

     RegCmnd = record
       SwActivo   :boolean;
       folio      :integer;
       hora       :TDateTime;
       Comando    :string[80];
       SwResp,
       SwNuevo    :boolean;
       Respuesta  :string[80];
     end;        

const idSTX = #2;
      idETX = #3;
      idACK = #6;
      idNAK = #21;
      MaxEspera2=20;
      MaxEspera31=10;
      MaxEspera3=20;
      MaximoDePosiciones = 32;

      // ---- Flujo controlado por el modulo IGAS (TipoClb = 5) ----
      ValorOn  = 93715;   // Preset que ACTIVA el flujo    (937.15)
      ValorOff = 92476;   // Preset que DESACTIVA el flujo (924.76)
      SegReintentoEsp = 3;   // Segundos sin respuesta antes de reenviar un comando de flujo
      SegLimiteEsp    = 30;  // Segundos maximos de un preset especial
      MaxIntentosEsp  = 3;
      ValorProteccion = 95750;  // 957.50 (ninguna) a 957.57 (todas): 1 lt=1, 10 lts=2, 20 lts=4

      // ---- Pasos de la secuencia de Flujo por Vehiculo ----
      pvLibre              = 0;
      pvEsperaEspecial     = 1;  // Preset especial con el flujo del vehiculo
      pvEsperaDisponible   = 2;  // Espera posicion disponible para el preset real
      pvAutorizaVenta      = 3;  // Preset real enviado, espera autorizacion
      pvVenta              = 4;  // Venta en curso hasta que la posicion queda inactiva
      pvError              = 5;  // Requiere DVC para restaurar el flujo
      pvRestaura           = 6;  // Espera posicion inactiva para restaurar el flujo
      pvEsperaRestauracion = 7;  // Preset especial con el flujo original
      pvCancelacion        = 8;  // DVC recibido, espera posicion inactiva
      // Pasos con tiempo limite SegLimiteEsp
      pvConTiempo = [pvEsperaEspecial, pvEsperaDisponible, pvAutorizaVenta,
        pvEsperaRestauracion, pvCancelacion];

type TMetodos = (NOTHING_e, INITIALIZE_e, PARAMETERS_e,
                 LOGIN_e, LOGOUT_e, PRICES_e, AUTHORIZE_e,
                 STOP_e, START_e, SELFSERVICE_e, FULLSERVICE_e,
                 BLOCK_e, UNBLOCK_e, PAYMENT_e, TRANSACTION_e,
                 STATUS_e, TOTALS_e, HALT_e, RUN_e, SHUTDOWN_e,
                 TERMINATE_e, STATE_e, TRACE_e, SAVELOGREQ_e,
                 RESPCMND_e, LOG_e, LOGREQ_e, EJECCMND_e, FLUSTD_e,
                 FLUMIN_e, FLUACT_e);



var
  SQLWReader: TSQLWReader;
  SwComandoB    :boolean;
  TPrecio:array[1..9] of real;
  TPosCarga:array[1..32] of tiposcarga;
  LPrecios :array[1..4] of Double;
  MaxPosCarga:integer;
  ContDA    :integer;
  SwAplicaCmnd,
  PreciosInicio,
  SwCerrar    :boolean;
  ListaCmnd    :TStrings;
  SwEspMin,
  SwEsperaRsp  :boolean;
  Token        :string;
  TabCmnd  :array[1..200] of RegCmnd;
  LinEstadoGen  :string;
  Licencia3Ok  :Boolean;
  // ---- Flujo TipoClb=5 ----
  TAdicf       :array[1..MaximoDePosiciones,1..3] of integer;
  StFlu,                 // 0 libre, 1/2 FLUSTD por enviar/enviado, 11/12 FLUMIN por enviar/enviado
  PosFlu,
  IntentosFlu  :integer;
  StProtec,              // 0 libre, 1 por enviar, 2 enviado
  PosProtec,
  IntentosProtec,
  ProteccionesWayne :integer;
  FlujoPorVehiculo :Boolean;

implementation

uses StrUtils, TypInfo, DateUtils, Math, UVersionModulo;

{$R *.DFM}

procedure ServiceController(CtrlCode: DWord); stdcall;
begin
  SQLWReader.Controller(CtrlCode);
end;

function TSQLWReader.GetServiceController: TServiceController;
begin
  Result := ServiceController;
end;

procedure TSQLWReader.ServiceExecute(Sender: TService);
var
  config:TIniFile;
  lic:string;
  razonSocial,licAdic:String;
  esLicTemporal:Boolean;
  fechaVenceLic:TDateTime;   
begin
  try
    config:= TIniFile.Create(ExtractFilePath(ParamStr(0)) +'PDISPENSARIOS.ini');
    rutaLog:=config.ReadString('CONF','RutaLog','C:\ImagenCo');
    ServerSocket1.Port:=config.ReadInteger('CONF','Puerto',8585);
    licencia:=config.ReadString('CONF','Licencia','');
    GSentinelKey:=licencia;
    ConfAdic:=config.ReadString('CONF','ConfAdic','');
    TipoClb:=config.ReadString('CONF','TipoClb','1');
    SwTipoClb5:=Copy(TipoClb,1,1)='5';
    FlujoPorVehiculo:=UpperCase(config.ReadString('CONF','FlujoPorVehiculo',''))='SI';
    minutosLog:=StrToInt(config.ReadString('CONF','MinutosLog','0'));
    ListaCmnd:=TStringList.Create;
    ServerSocket1.Active:=True;
    detenido:=True;
    SwComandoN:=false;
    SwReinicio:=False;
    estado:=-1;
    SwComandoB:=false;
    horaLog:=Now;
    ListaLog:=TStringList.Create;
    ListaLogPetRes:=TStringList.Create;

    //LicenciaAdic
    razonSocial:=config.ReadString('CONF','RazonSocial','');
    licAdic:=config.ReadString('CONF','LicCVL7','');
    esLicTemporal:=config.ReadString('CONF','LicCVL7FechaVence','')<>'';
    fechaVenceLic:=StrToDateDef(config.ReadString('CONF','LicCVL7FechaVence','01/01/1900'),0);

    try
      Licencia3Ok:=LicenciaValida2(razonSocial,'CVL7','3.1','Abierta',licAdic,1,esLicTemporal,fechaVenceLic);
    except
      Licencia3Ok:=false;
    end;

    if not Licencia3Ok then
      ListaLog.Add('Datos Licencia CVL7 invalida: '+razonSocial+'-'+licAdic+'-'+BoolToStr(esLicTemporal)+'-'+DateToStr(fechaVenceLic));

    while not Terminated do
      ServiceThread.ProcessRequests(True);
    ServerSocket1.Active := False;
  except
    on e:exception do begin
      ListaLog.Add('Error al iniciar servicio: '+e.Message);
      ListaLog.SaveToFile(rutaLog+'\LogDispPetRes'+FiltraStrNum(FechaHoraToStr(Now))+'.txt');
    end;
  end;
end;

procedure TSQLWReader.ServerSocket1ClientRead(Sender: TObject;
  Socket: TCustomWinSocket);
  var
    mensaje,comando,checksum,parametro:string;
    i:Integer;
    chks_valido:Boolean;
    metodoEnum:TMetodos;
begin
  try
    mensaje:=Socket.ReceiveText;
    AgregaLogPetRes('R '+mensaje);
    if UpperCase(ExtraeElemStrSep(mensaje,1,'|'))='DISPENSERSX' then begin
      try
        if NoElemStrSep(mensaje,'|')>=2 then begin

          comando:=UpperCase(ExtraeElemStrSep(mensaje,2,'|'));

          if NoElemStrSep(mensaje,'|')>2 then begin
            for i:=3 to NoElemStrSep(mensaje,'|') do
              parametro:=parametro+ExtraeElemStrSep(mensaje,i,'|')+'|';

            if parametro[Length(parametro)]='|' then
              Delete(parametro,Length(parametro),1);
          end;

          metodoEnum := TMetodos(GetEnumValue(TypeInfo(TMetodos), comando+'_e'));

          case metodoEnum of
            EJECCMND_e:
              Socket.SendText('DISPENSERSX|EJECCMND|True|'+IntToStr(EjecutaComando(parametro))+'|');
            FLUSTD_e:
              Socket.SendText('DISPENSERSX|FLUSTD|'+FluStd(parametro));
            FLUMIN_e:
              Socket.SendText('DISPENSERSX|FLUMIN|'+FluMin);
            FLUACT_e:
              Socket.SendText('DISPENSERSX|FLUACT|'+FluAct(parametro));
            RESPCMND_e:
              Socket.SendText('DISPENSERSX|RESPCMND|'+RespuestaComando(parametro));
          else
            Socket.SendText('DISPENSERSX|'+comando+'|False|Comando desconocido|');
          end;
        end
        else
          Socket.SendText('DISPENSERSX|'+mensaje+'|False|Comando desconocido|');
      except
        on e:Exception do begin
          AgregaLogPetRes('Error ServerSocket1ClientRead: '+e.Message);
          GuardarLogPetRes;
          Socket.SendText('DISPENSERSX|'+comando+'|False|'+e.Message+'|');
        end;
      end;
    end
    else begin
      for i:=1 to Length(mensaje) do begin
        if mensaje[i]=#2 then begin
          mensaje:=Copy(mensaje,i+1,Length(mensaje)-i);
          Break;
        end;
      end;
      for i:=Length(mensaje) downto 1 do begin
        if mensaje[i]=#3 then begin
          checksum:=Copy(mensaje,i+1,4);
          mensaje:=Copy(mensaje,1,i-1);
          Break;
        end;
      end;
      chks_valido:=checksum=CRC16(mensaje);
      if mensaje[1]='|' then
        Delete(mensaje,1,1);
      if mensaje[Length(mensaje)]='|' then
        Delete(mensaje,Length(mensaje),1);
      if NoElemStrSep(mensaje,'|')>=2 then begin
        if UpperCase(ExtraeElemStrSep(mensaje,1,'|'))<>'DISPENSERS' then begin
          Responder(Socket,'DISPENSERS|False|Este servicio solo procesa solicitudes de dispensarios|');
          Exit;
        end;

        comando:=UpperCase(ExtraeElemStrSep(mensaje,2,'|'));

        if not chks_valido then begin
          Responder(Socket,'DISPENSERS|'+comando+'|False|Checksum invalido|');
          Exit;
        end;

        if NoElemStrSep(mensaje,'|')>2 then begin
          for i:=3 to NoElemStrSep(mensaje,'|') do
            parametro:=parametro+ExtraeElemStrSep(mensaje,i,'|')+'|';

          if parametro[Length(parametro)]='|' then
            Delete(parametro,Length(parametro),1);
        end;

        metodoEnum := TMetodos(GetEnumValue(TypeInfo(TMetodos), comando+'_e'));

        case metodoEnum of
          NOTHING_e:
            Responder(Socket, 'DISPENSERS|NOTHING|True|');
          INITIALIZE_e:
            Responder(Socket, 'DISPENSERS|INITIALIZE|'+Inicializar(parametro));
          PARAMETERS_e:
            Responder(Socket, 'DISPENSERS|PARAMETERS|True|');
          LOGIN_e:
            Responder(Socket, 'DISPENSERS|LOGIN|'+Login(parametro));
          LOGOUT_e:
            Responder(Socket, 'DISPENSERS|LOGOUT|'+Logout);
          PRICES_e:
            Responder(Socket, 'DISPENSERS|PRICES|'+IniciaPrecios(parametro));
          AUTHORIZE_e:
            Responder(Socket, 'DISPENSERS|AUTHORIZE|'+AutorizarVenta(parametro));
          STOP_e:
            Responder(Socket, 'DISPENSERS|STOP|'+DetenerVenta(parametro));
          START_e:
            Responder(Socket, 'DISPENSERS|START|'+ReanudarVenta(parametro));
          SELFSERVICE_e:
            Responder(Socket, 'DISPENSERS|SELFSERVICE|'+ActivaModoPrepago(parametro));
          FULLSERVICE_e:
            Responder(Socket, 'DISPENSERS|FULLSERVICE|'+DesactivaModoPrepago(parametro));
          BLOCK_e:
            Responder(Socket, 'DISPENSERS|BLOCK|'+Bloquear(parametro));
          UNBLOCK_e:
            Responder(Socket, 'DISPENSERS|UNBLOCK|'+Desbloquear(parametro));
          PAYMENT_e:
            Responder(Socket, 'DISPENSERS|PAYMENT|'+FinVenta(parametro));
          TRANSACTION_e:
            Responder(Socket, 'DISPENSERS|TRANSACTION|'+TransaccionPosCarga(parametro));
          STATUS_e:
            Responder(Socket, 'DISPENSERS|STATUS|'+EstadoPosiciones(parametro));
          TOTALS_e:
            Responder(Socket, 'DISPENSERS|TOTALS|'+TotalesBomba(parametro));
          HALT_e:
            Responder(Socket, 'DISPENSERS|HALT|'+Detener);
          RUN_e:
            Responder(Socket, 'DISPENSERS|RUN|'+Iniciar);
          SHUTDOWN_e:
            Responder(Socket, 'DISPENSERS|SHUTDOWN|'+Shutdown);
          TERMINATE_e:
            Responder(Socket, 'DISPENSERS|TERMINATE|'+Terminar);
          STATE_e:
            Responder(Socket, 'DISPENSERS|STATE|'+ObtenerEstado);
          TRACE_e:
            Responder(Socket, 'DISPENSERS|TRACE|'+GuardarLog);
          SAVELOGREQ_e:
            Responder(Socket, 'DISPENSERS|SAVELOGREQ|'+GuardarLogPetRes);
          RESPCMND_e:
            Responder(Socket, 'DISPENSERS|RESPCMND|'+RespuestaComando(parametro));
          LOG_e:
            Socket.SendText('DISPENSERS|LOG|'+ObtenerLog(StrToIntDef(parametro, 0)));
          LOGREQ_e:
            Socket.SendText('DISPENSERS|LOGREQ|'+ObtenerLogPetRes(StrToIntDef(parametro, 0)));
        else
          Responder(Socket, 'DISPENSERS|'+comando+'|False|Comando desconocido|');
        end;
      end
      else
        Responder(Socket,'DISPENSERS|'+mensaje+'|False|Comando desconocido|');
    end;
  except
    on e:Exception do begin
      AgregaLogPetRes('Error: '+e.Message);
      GuardarLogPetRes;
      Responder(Socket,'DISPENSERS|'+comando+'|False|'+e.Message+'|');
    end;
  end;
end;

function TSQLWReader.CRC16(Data: AnsiString): AnsiString;
var
  aCrc:TCRC;
  pin : Pointer;
  insize:Cardinal;
begin
  insize:=Length(Data);
  pin:=@Data[1];
  aCrc:=TCRC.Create(CRC16Desc);
  aCrc.CalcBlock(pin,insize);
  Result:=UpperCase(IntToHex(aCrc.Finish,4));
  aCrc.Destroy;
end;

procedure TSQLWReader.AgregaLogPetRes(lin: string);
var lin2:string;
    i:integer;
begin
  lin2:=FechaHoraExtToStr(now)+' ';
  for i:=1 to length(lin) do
    case lin[i] of
      #1:lin2:=lin2+'<SOH>';
      #2:lin2:=lin2+'<STX>';
      #3:lin2:=lin2+'<ETX>';
      #6:lin2:=lin2+'<ACK>';
      #21:lin2:=lin2+'<NAK>';
      #23:lin2:=lin2+'<ETB>';
      else lin2:=lin2+lin[i];
    end;  
  while ListaLogPetRes.Count>10000 do
    ListaLogPetRes.Delete(0);
  ListaLogPetRes.Add(lin2);
end;

procedure TSQLWReader.Responder(socket: TCustomWinSocket;
  resp: string);
begin
  socket.SendText(#1#2+resp+#3+CRC16(resp)+#23);
  AgregaLogPetRes('E '+#1#2+resp+#3+CRC16(resp)+#23);
end;

function TSQLWReader.Inicializar(msj: string): string;
var
  js: TlkJSONBase;
  consolas,dispensarios,productos: TlkJSONbase;
  i,productID: Integer;
  datosPuerto,json,variables,variable:string;
  config:TIniFile;
begin
  try
    // Un INITIALIZE con el servicio ya inicializado lo reinicia con la nueva configuracion
    if estado>-1 then begin
      AgregaLog('INITIALIZE con servicio inicializado (estado '+IntToStr(estado)+'), se reinicializa');
      LiberaInicializacion;
    end;

    json:=ExtraeElemStrSep(msj,1,'|');
    variables:=ExtraeElemStrSep(msj,2,'|');

    WayneFusion:='No';
    WayneFusionV3:='No';
    MapeoFusion:='No';
    AjusteWayne:='No';
    WayneValidaImporteDespacho:='No';
    InicializaWayne:='Si';
    TierLavelWayne:='0';
    ModoPrecioWayne:='1';
    DecimalesPresetWayne:=-1;
    DecimalesPresetWayneLitros:=3;
    Con_DigitoAjuste:=0;
    SoportaSeleccionProducto:='Si';
    Con_Precio:=0;
    for i:=1 to NoElemStrEnter(variables) do begin
      variable:=ExtraeElemStrEnter(variables,i);
      if UpperCase(ExtraeElemStrSep(variable,1,'='))='WAYNEFUSION' then
        WayneFusion:=ExtraeElemStrSep(variable,2,'=')
      else if UpperCase(ExtraeElemStrSep(variable,1,'='))='WAYNEFUSIONV3' then
        WayneFusionV3:=ExtraeElemStrSep(variable,2,'=')
      else if UpperCase(ExtraeElemStrSep(variable,1,'='))='MAPEOFUSION' then
        MapeoFusion:=ExtraeElemStrSep(variable,2,'=')
      else if UpperCase(ExtraeElemStrSep(variable,1,'='))='AJUSTEWAYNE' then
        AjusteWayne:=ExtraeElemStrSep(variable,2,'=')
      else if UpperCase(ExtraeElemStrSep(variable,1,'='))='WAYNEVALIDAIMPORTEDESPACHO' then
        WayneValidaImporteDespacho:=ExtraeElemStrSep(variable,2,'=')
      else if UpperCase(ExtraeElemStrSep(variable,1,'='))='INICIALIZAWAYNE' then
        InicializaWayne:=ExtraeElemStrSep(variable,2,'=')
      else if UpperCase(ExtraeElemStrSep(variable,1,'='))='TIERLAVELWAYNE' then
        TierLavelWayne:=ExtraeElemStrSep(variable,2,'=')
      else if UpperCase(ExtraeElemStrSep(variable,1,'='))='MODOPRECIOWAYNE' then
        ModoPrecioWayne:=ExtraeElemStrSep(variable,2,'=')
      else if UpperCase(ExtraeElemStrSep(variable,1,'='))='DECIMALESPRESETWAYNE' then
        DecimalesPresetWayne:=StrToInt(ExtraeElemStrSep(variable,2,'='))
      else if UpperCase(ExtraeElemStrSep(variable,1,'='))='DECIMALESPRESETWAYNELITROS' then
        DecimalesPresetWayneLitros:=StrToInt(ExtraeElemStrSep(variable,2,'='))
      else if UpperCase(ExtraeElemStrSep(variable,1,'='))='CONDIGITOAJUSTE' then
        Con_DigitoAjuste:=StrToInt(ExtraeElemStrSep(variable,2,'='))
      else if UpperCase(ExtraeElemStrSep(variable,1,'='))='CONPRECIO' then
        Con_Precio:=StrToInt(ExtraeElemStrSep(variable,2,'='))
      else if UpperCase(ExtraeElemStrSep(variable,1,'='))='SOPORTASELECCIONPRODUCTO' then
        SoportaSeleccionProducto:=ExtraeElemStrSep(variable,2,'=');
    end;

    js := TlkJSON.ParseText(json);
    consolas := js.Field['Consoles'];

    datosPuerto:=VarToStr(consolas.Child[0].Field['Connection'].Value);

    Result:=IniciaPSerial(datosPuerto);

    if Result<>'' then
      Exit;

    dispensarios := js.Field['Dispensers'];

    Result:=AgregaPosCarga(dispensarios);

    if Result<>'' then
      Exit;

    // En TipoClb=5 la base de flujo por manguera se toma de ConfAdic
    if SwTipoClb5 then begin
      config:=TIniFile.Create(ExtractFilePath(ParamStr(0))+'PDISPENSARIOS.ini');
      try
        ConfAdic:=config.ReadString('CONF','ConfAdic','');
      finally
        config.Free;
      end;
      CargaFlujoBase(ConfAdic);
    end;

    productos := js.Field['Products'];

    PreciosInicio:=False;
    estado:=0;
    Result:='True|';
  except
    on e:Exception do
      Result:='False|Excepcion: '+e.Message+'|';
  end;
end;

procedure TSQLWReader.LiberaInicializacion;
var
  i:Integer;
begin
  // Detiene el sondeo, cierra el puerto y deja el servicio como no inicializado
  Timer1.Enabled:=False;
  if pSerial.Open then
    pSerial.Open:=False;
  for i:=1 to 200 do begin
    TabCmnd[i].SwActivo:=False;
    TabCmnd[i].SwResp:=False;
  end;
  ListaCmnd.Clear;
  StFlu:=0;
  PosFlu:=0;
  IntentosFlu:=0;
  StProtec:=0;
  PosProtec:=0;
  IntentosProtec:=0;
  // Estado de recepcion serial
  LineaBuff:='';
  Linea:='';
  LineaTimer:='';
  FinLinea:=False;
  SwBcc:=False;
  SwEsperaRsp:=False;
  SwComandoN:=False;
  SwComandoB:=False;
  ContadorAlarma:=0;
  for i:=1 to 4 do
    LPrecios[i]:=0;
  detenido:=True;
  estado:=-1;
end;

function TSQLWReader.IniciaPSerial(
  datosPuerto: string): string;
var
  puerto:string;
begin
  try
    if pSerial.Open then begin
      Result:='False|El puerto ya se encontraba abierto|';
      Exit;
    end;

    puerto:=ExtraeElemStrSep(datosPuerto,2,',');
    if Length(puerto)>=4 then begin
      if StrToIntDef(Copy(puerto,4,Length(puerto)-3),-99)=-99 then begin
        Result:='False|Favor de indicar un numero de puerto correcto|';
        Exit;
      end
      else
        pSerial.ComNumber:=StrToInt(Copy(puerto,4,Length(puerto)-3));
    end
    else begin
      if StrToIntDef(ExtraeElemStrSep(datosPuerto,2,','),-99)=-99 then begin
        Result:='False|Favor de indicar un numero de puerto correcto|';
        Exit;
      end
      else
        pSerial.ComNumber:=StrToInt(ExtraeElemStrSep(datosPuerto,2,','));
    end;

    if StrToIntDef(ExtraeElemStrSep(datosPuerto,3,','),-99)=-99 then begin
      Result:='False|Favor de indicar los baudios correctos|';
      Exit;
    end
    else
      pSerial.Baud:=StrToInt(ExtraeElemStrSep(datosPuerto,3,','));

    if ExtraeElemStrSep(datosPuerto,4,',')<>'' then begin
      case ExtraeElemStrSep(datosPuerto,4,',')[1] of
        'N':pSerial.Parity:=pNone;
        'E':pSerial.Parity:=pEven;
        'O':pSerial.Parity:=pOdd;
        else begin
          Result:='False|Favor de indicar una paridad correcta [N,E,O]|';
          Exit;
        end;
      end;
    end
    else begin
      Result:='False|Favor de indicar una paridad [N,E,O]|';
      Exit;
    end;

    if StrToIntDef(ExtraeElemStrSep(datosPuerto,5,','),-99)=-99 then begin
      Result:='False|Favor de indicar los bits de datos correctos|';
      Exit;
    end
    else
      pSerial.DataBits:=StrToInt(ExtraeElemStrSep(datosPuerto,5,','));

    if StrToIntDef(ExtraeElemStrSep(datosPuerto,6,','),-99)=-99 then begin
      Result:='False|Favor de indicar los bits de paro correctos|';
      Exit;
    end
    else
      pSerial.StopBits:=StrToInt(ExtraeElemStrSep(datosPuerto,6,','));
  except
    on e:Exception do
      Result:='False|Excepcion: '+e.Message+'|';
  end;
end;

function TSQLWReader.AgregaPosCarga(
  posiciones: TlkJSONbase): string;
var
  i,j,xpos,xcomb,conPosicion:integer;
  dataPos:string;
  mangueras:TlkJSONbase;
begin
  try
    if not detenido then begin
      Result:='False|Es necesario detener el proceso antes de inicializar las posiciones de carga|';
      Exit;
    end;

    MaxPosCarga:=0;
    for i:=1 to 32 do with TPosCarga[i] do begin
      tag:=1;
      estatus:=-1;
      estatusant:=-1;
      NoComb:=0;
      for j:=1 to 4 do begin
        TotalLitros[j]:=0;
        TotalLtsAnt[j]:=0;
        SwCargaTotales[j]:=true;
        TDiga[j]:=0;
        TDigPreset[j]:=-1;
      end;
      Importeant:=0;
      Mensaje:='';
      SwCargando:=false;
      Sw3virtual:=false;
      SwCargaLectura:=true;
      SwMapea:=false;
      SwActivo:=false;
      SwParado:=false;
      SwDeshabilitado:=false;
      SwFINV:=false;
      LogPresetEsp:=false;
      SwOCC:=false;
      ContDetenido:=0;
      ContOcc:=0;
      tipopago:=0;
      finventa:=0;
      SwArosMag:=false;
      SwArosMag_stop:=false;
      EspCancela:=EspPaso<>0;
      EspPaso:=0;
      EspResultado:=0;
      EspIntentos:=0;
      FluAct:=false;
      FluActMang:=0;
      FluActIntentos:=0;
      swflujovehiculo:=false;
      flujovehiculo:=0;
      PasoPresetVehiculo:=pvLibre;
      MangPresetVehiculo:=0;
      CombPresetVehiculo:=0;
      PesosPresetVehiculo:=0;
      LitrosPresetVehiculo:=0;
      for j:=1 to 3 do begin
        TAdicf[i,j]:=0;
        FluActPendiente[j]:=false;
        FluActConfigurado[j]:=false;
      end;
    end;

    for i:=0 to posiciones.Count-1 do begin
      xpos:=posiciones.Child[i].Field['DispenserId'].Value;
      if (xpos>0)and(xpos>MaxPosCarga) then
        MaxPosCarga:=xpos;
      with TPosCarga[xpos] do begin
        SwDesp:=false;
        SwPrec:=false;
        ModoOpera:='Prepago';
        esDiesel:=True;
        //Mapa:=Q_BombIbImpreTarjetas.AsString;
        if InicializaWayne='Si' then
          RefrescaEnllavados:=true
        else
          RefrescaEnllavados:=false;

        mangueras:=posiciones.Child[i].Field['Hoses'];
        for j:=0 to mangueras.Count-1 do begin
          xcomb:=mangueras.Child[j].Field['ProductId'].Value;
          conPosicion:=mangueras.Child[j].Field['HoseId'].Value;

          // Cada manguera ocupa su lugar, aunque repita producto
          if NoComb<4 then begin
            inc(NoComb);
            TComb[NoComb]:=xcomb;
            if xcomb in [1,2] then
              esDiesel:=False;
            if conPosicion>0 then
              TPos[NoComb]:=conPosicion
            else if NoComb<=4 then
              TPos[NoComb]:=NoComb
            else
              TPos[NoComb]:=1;
            TMang[NoComb]:=conPosicion;
            TPrec[TPos[NoComb]]:=Con_Precio;
            TDiga[1]:=Con_DigitoAjuste;
            TDigvol[TPos[NoComb]]:=DigitoAjusteVol;
            TDigPreset[TPos[NoComb]]:=DigitoAjustePreset;
          end;
        end;
      end;
    end;
  except
    on e:Exception do
      Result:='False|Excepcion: '+e.Message+'|';
  end;
end;

function TSQLWReader.Login(mensaje: string): string;
var
  usuario,password:string;
begin
  usuario:=ExtraeElemStrSep(mensaje,1,'|');
  password:=ExtraeElemStrSep(mensaje,2,'|');
  if MD5(usuario+'|'+FormatDateTime('yyyy-mm-dd',Date)+'T'+FormatDateTime('hh:nn',Now))<>password then
    Result:='False|Password invalido|'
  else begin
    Token:=MD5(usuario+'|'+FormatDateTime('yyyy-mm-dd',Date)+'T'+FormatDateTime('hh:nn',Now));
    Result:='True|'+Token+'|';
  end;
end;

function TSQLWReader.Logout: string;
begin
  Token:='';
  Result:='True|';
end;

function TSQLWReader.MD5(const usuario: string): string;
var
  idmd5:TIdHashMessageDigest5;
  hash:T4x4LongWordRecord;
begin
  idmd5 := TIdHashMessageDigest5.Create;
  hash := idmd5.HashValue(usuario);
  Result := idmd5.AsHex(hash);
  Result := AnsiLowerCase(Result);
  idmd5.Destroy;
end;

function TSQLWReader.IniciaPrecios(msj: string): string;
var
  ss:string;
  precioComb:Double;
  xpos,i:Integer;
  entro:Boolean;
begin
  try
    for i:=1 to NoElemStrSep(msj,'|') do begin
      precioComb:=StrToFloatDef(ExtraeElemStrSep(msj,i,'|'),-1);
      if precioComb<=0 then
        Continue;
      LPrecios[i]:=precioComb;
      if ValidaCifra(precioComb,2,2)='OK' then begin
        if precioComb>=0.01 then begin
          if WayneFusion='No' then begin
            ComandoConsola('a'+IntToStr(i)+TierLavelWayne+'1'+'0'+IntToClaveNum(Trunc(precioComb*100+0.5),4)); // contado
            EsperaMiliSeg(300);
            ComandoConsola('a'+IntToStr(i)+TierLavelWayne+'0'+'0'+IntToClaveNum(Trunc(precioComb*100+0.5),4)); // credito
            EsperaMiliSeg(300);
          end
          else begin
            ComandoConsola('a'+IntToStr(i)+TierLavelWayne+'1'+'0'+PrecioFusion(precioComb)); // contado
            esperamiliseg(300);
            ComandoConsola('a'+IntToStr(i)+TierLavelWayne+'0'+'0'+PrecioFusion(precioComb));  // credito
            esperamiliseg(300);
          end;
          entro:=True;
        end;
      end;
    end;
    if entro then
      Result:='True|'
    else
      Result:='False|No se encontraron precios validos|';
  except
    on e:Exception do
      Result:='False|Excepcion: '+e.Message+'|';
  end;
end;

// Precio para el comando 'a' en Fusion: V2 = 4 digitos + '0', V3 = '0' + 4 digitos
function TSQLWReader.PrecioFusion(xprecio: real): string;
begin
  if WayneFusionV3='Si' then
    result:='0'+IntToClaveNum(Trunc(xprecio*100+0.5),4)
  else
    result:=IntToClaveNum(Trunc(xprecio*100+0.5),4)+'0';
end;

function TSQLWReader.ValidaCifra(xvalor: real; xenteros,
  xdecimales: byte): string;
var xmax,xaux:real;
    i:integer;
begin
  if xvalor<-0.0001 then begin
    result:='Valor negativo no permitido';
    exit;
  end;
  xmax:=1;
  for i:=1 to xenteros do
    xmax:=xmax*10;
  if xvalor>(xmax-0.0000000001) then begin
    result:='Valor excede maximo permitido';
    exit;
  end;
  xaux:=AjustaFloat(xvalor,xdecimales);
  if abs(xaux-xvalor)>0.000000001 then begin
    if xdecimales=0 then
      result:='Solo se permiten valores enteros'
    else
      result:='Numero de decimales excede maximo permitido';
    exit;
  end;
  result:='OK';
end;

function TSQLWReader.FechaHoraExtToStr(
  FechaHora: TDateTime): String;
begin
  result:=FechaPaq(FechaHora)+' '+FormatDatetime('hh:mm:ss.zzz',FechaHora);
end;

procedure TSQLWReader.ComandoConsola(ss: string);
var s1:string;
    cc:char;
begin
  LinCmnd:=ss;
  CharCmnd:=LinCmnd[1];
  SwEsperaRsp:=true;
  ContEsperaRsp:=0;
  inc(ContadorAlarma);
  if ContadorAlarma>10 then
    LinEstadoGen:=CadenaStr(length(LinEstadoGen),'0');
  Timer1.Enabled:=false;
  try
    LineaBuff:='';
    cc:=CalculaBCC(ss+#3);
    s1:=#2+ss+#3+CC;
    if pSerial.OutBuffFree >= Length(S1) then begin
      AgregaLog('E '+s1);
      if pSerial.Open then
        pSerial.PutString(S1);
    end;
  finally
    Timer1.Enabled:=true;
  end;
end;

function TSQLWReader.CalculaBCC(ss: string): char;
var xc,cc:char;
    i:integer;
begin
  xc:=ss[1];
  for i:=2 to length(ss) do begin
    cc:=ss[i];
    xc:=XorChar(xc,cc);
  end;
  result:=xc;
end;

procedure TSQLWReader.AgregaLog(lin: string);
var lin2:string;
    i:integer;
begin
  lin2:=FechaHoraExtToStr(now)+' ';
  for i:=1 to length(lin) do
    case lin[i] of
      #1:lin2:=lin2+'<SOH>';
      #2:lin2:=lin2+'<STX>';
      #3:lin2:=lin2+'<ETX>';
      #6:lin2:=lin2+'<ACK>';
      #21:lin2:=lin2+'<NAK>';
      #23:lin2:=lin2+'<ETB>';
      else lin2:=lin2+lin[i];
    end;
  while ListaLog.Count>10000 do
    ListaLog.Delete(0);
  ListaLog.Add(lin2);
end;

function TSQLWReader.XorChar(c1, c2: char): char;
var bits1,bits2,bits3:array[0..7] of boolean;
    nn,n1,n2,i,nr:byte;
begin
  n1:=ord(c1);
  n2:=ord(c2);
  nr:=0;
  for i:=0 to 7 do begin
    nn:=n1 mod 2;
    bits1[i]:=(nn=1);
    n1:=n1 div 2;

    nn:=n2 mod 2;
    bits2[i]:=(nn=1);
    n2:=n2 div 2;

    bits3[i]:=bits1[i] xor bits2[i];
    if bits3[i] then
      case i of
        0:nr:=nr+1;
        1:nr:=nr+2;
        2:nr:=nr+4;
        3:nr:=nr+8;
        4:nr:=nr+16;
        5:nr:=nr+32;
        6:nr:=nr+64;
        7:nr:=nr+128;
      end;
  end;
  result:=char(nr);
end;

function TSQLWReader.EjecutaComando(xCmnd: string): integer;
var ind:integer;
begin
  // busca un registro disponible
  ind:=0;
  repeat
    inc(ind);
    if (TabCmnd[ind].SwActivo)and((now-TabCmnd[ind].hora)>tmMinuto) then begin
      TabCmnd[ind].SwActivo:=false;
      TabCmnd[ind].SwResp:=false;
      TabCmnd[ind].SwNuevo:=true;
    end;
  until (not TabCmnd[ind].SwActivo)or(ind>200);
  // Si no lo encuentra se sale
  if ind>200 then begin
    result:=0;
    exit;
  end;
  // envia el comando
  with TabCmnd[ind] do begin
    inc(FolioCmnd);
    if FolioCmnd<=0 then
      FolioCmnd:=1;
    Folio:=FolioCmnd;
    hora:=Now;
    SwActivo:=true;
    Comando:=xCmnd;
    SwResp:=false;
    Respuesta:='';
    TabCmnd[ind].SwNuevo:=true;
  end;
  Result:=FolioCmnd;
end;

function TSQLWReader.AutorizarVenta(msj: string): string;
var
  cmd,cantidad,posCarga,comb,finv:string;
begin
  try

    if StrToFloatDef(ExtraeElemStrSep(msj,4,'|'),0)>0 then begin
      cmd:='OCL';
      cantidad:=ExtraeElemStrSep(msj,4,'|');
    end
    else if StrToFloatDef(ExtraeElemStrSep(msj,3,'|'),-99)<>-99 then begin
      cmd:='OCC';
      cantidad:=ExtraeElemStrSep(msj,3,'|');
    end
    else begin
      Result:='False|Favor de indicar la cantidad que se va a despachar|';
      Exit;
    end;

    posCarga:=ExtraeElemStrSep(msj,1,'|');

    if posCarga='' then begin
      Result:='False|Favor de indicar la posicion de carga|';
      Exit;
    end;

    comb:=ExtraeElemStrSep(msj,2,'|');

    if comb='' then
      comb:='00';

    finv:=ExtraeElemStrSep(msj,5,'|');

    if finv='0' then
      finv:='1'
    else
      finv:='0';

    Result:='True|'+IntToStr(EjecutaComando(cmd+' '+posCarga+' '+cantidad+' '+comb+' '+finv))+'|';
  except
    on e:Exception do
      Result:='False|Excepcion: '+e.Message+'|';
  end;
end;

function TSQLWReader.DetenerVenta(msj: string): string;
begin
  try
    if StrToIntDef(msj,-1)=-1 then begin
      Result:='False|Favor de indicar correctamente la posicion de carga|';
      Exit;
    end;

    Result:='True|'+IntToStr(EjecutaComando('DVC '+msj))+'|';
  except
    on e:Exception do
      Result:='False|Excepcion: '+e.Message+'|';
  end;
end;

function TSQLWReader.ReanudarVenta(msj: string): string;
begin
  try
    if StrToIntDef(msj,-1)=-1 then begin
      Result:='False|Favor de indicar correctamente la posicion de carga|';
      Exit;
    end;

    Result:='True|'+IntToStr(EjecutaComando('REANUDAR '+msj))+'|';
  except
    on e:Exception do
      Result:='False|Excepcion: '+e.Message+'|';
  end;
end;

function TSQLWReader.ActivaModoPrepago(msj: string): string;
var
  xpos:Integer;
begin
  try
    xpos:=StrToIntDef(msj,-1);
    if xpos=-1 then begin
      Result:='False|Favor de indicar correctamente la posicion de carga|';
      Exit;
    end;

    if xpos=0 then begin
      for xpos:=1 to MaxPosCarga do
        TPosCarga[xpos].ModoOpera:='Prepago';
    end
    else if (xpos in [1..maxposcarga]) then
      TPosCarga[xpos].ModoOpera:='Prepago';

    Result:='True|';
  except
    on e:Exception do
      Result:='False|Excepcion: '+e.Message+'|';
  end;
end;

function TSQLWReader.DesactivaModoPrepago(msj: string): string;
var
  xpos:Integer;
begin
  try
    xpos:=StrToIntDef(msj,-1);
    if xpos=-1 then begin
      Result:='False|Favor de indicar correctamente la posicion de carga|';
      Exit;
    end;

    if xpos=0 then begin
      for xpos:=1 to MaxPosCarga do
        TPosCarga[xpos].ModoOpera:='Prepago';
    end
    else if (xpos in [1..maxposcarga]) then
      TPosCarga[xpos].ModoOpera:='Prepago';

    Result:='True|';
  except
    on e:Exception do
      Result:='False|Excepcion: '+e.Message+'|';
  end;
end;

function TSQLWReader.Bloquear(msj: string): string;
var
  xpos:Integer;
begin
  try
    xpos:=StrToIntDef(msj,-1);

    if xpos<0 then begin
      Result:='False|Favor de indicar correctamente la posicion de carga|';
      Exit;
    end;

    if (xpos<=MaximoDePosiciones) then begin
      if xpos=0 then begin
        for xpos:=1 to MaxPosCarga do
          TPosCarga[xpos].SwDesHabilitado:=True;
        Result:='True|';
      end
      else if (xpos in [1..maxposcarga]) then begin
        TPosCarga[xpos].SwDesHabilitado:=True;
        Result:='True|';
      end;
    end
    else Result:='False|Posicion no Existe|';
  except
    on e:Exception do
      Result:='False|Excepcion: '+e.Message+'|';
  end;
end;

function TSQLWReader.Desbloquear(msj: string): string;
var
  xpos:Integer;
begin
  try
    xpos:=StrToIntDef(msj,-1);

    if xpos<0 then begin
      Result:='False|Favor de indicar correctamente la posicion de carga|';
      Exit;
    end;

    if (xpos<=MaximoDePosiciones) then begin
      if xpos=0 then begin
        for xpos:=1 to MaxPosCarga do
          TPosCarga[xpos].SwDesHabilitado:=False;
        Result:='True|';
      end
      else if (xpos in [1..maxposcarga]) then begin
        TPosCarga[xpos].SwDesHabilitado:=False;
        Result:='True|';
      end;
    end
    else Result:='False|Posicion no Existe|';
  except
    on e:Exception do
      Result:='False|Excepcion: '+e.Message+'|';
  end;
end;

function TSQLWReader.FinVenta(msj: string): string;
begin
  try
    if StrToIntDef(msj,-1)=-1 then begin
      Result:='False|Favor de indicar correctamente la posicion de carga|';
      Exit;
    end;

    Result:='True|'+IntToStr(EjecutaComando('FINV '+msj))+'|';
  except
    on e:Exception do
      Result:='False|Excepcion: '+e.Message+'|';
  end;
end;

function TSQLWReader.TransaccionPosCarga(msj: string): string;
var
  xpos:Integer;
begin
  try
    xpos:=StrToIntDef(msj,-1);
    if xpos<0 then begin
      Result:='False|Favor de indicar correctamente la posicion de carga|';
      Exit;
    end;

    if xpos>MaxPosCarga then begin
      Result:='False|La posicion de carga no se encuentra registrada|';
      Exit;
    end;

    with TPosCarga[xpos] do
      Result:='True|'+FormatDateTime('yyyy-mm-dd',HoraOcc)+'T'+FormatDateTime('hh:nn',HoraOcc)+'|'+IntToStr(MangActual)+'|'+IntToStr(CombActual)+'|'+
              FormatFloat('0.000',volumen)+'|'+FormatFloat('0.00',precio)+'|'+FormatFloat('0.00',importe)+'|';
  except
    on e:Exception do
      Result:='False|Excepcion: '+e.Message+'|';
  end;
end;

function TSQLWReader.EstadoPosiciones(msj: string): string;
var
  xpos:Integer;
begin
  try
    xpos:=StrToIntDef(msj,-1);
    if xpos<0 then begin
      Result:='False|Favor de indicar correctamente la posicion de carga|';
      Exit;
    end;

    if LinEstadoGen='' then begin
      Result:='False|Error de comunicacion|';
      Exit;
    end;    

    if xpos>0 then
      Result:='True|'+LinEstadoGen[xpos]+'|'
    else
      Result:='True|'+LinEstadoGen+'|';
  except
    on e:Exception do
      Result:='False|Excepcion: '+e.Message+'|';
  end;
end;

function TSQLWReader.TotalesBomba(msj: string): string;
var
  xpos,xfolioCmnd:Integer;
  valor:string;
begin
  try
    xpos:=StrToIntDef(msj,-1);
    if xpos<1 then begin
      Result:='False|Favor de indicar correctamente la posicion de carga|';
      Exit;
    end;

    xfolioCmnd:=EjecutaComando('TOTAL'+' '+IntToStr(xpos));

    valor:=IfThen(xfolioCmnd>0, 'True', 'False');

    Result:=valor+'|0|0|0|0|0|0|'+IntToStr(xfolioCmnd)+'|';
  except
    on e:Exception do
      Result:='False|Excepcion: '+e.Message+'|';
  end;
end;

function TSQLWReader.Detener: string;
begin
  try
    if estado=-1 then begin
      Result:='False|El proceso no se ha iniciado aun|';
      Exit;
    end;

    if not detenido then begin
      pSerial.Open:=False;
      Timer1.Enabled:=False;
      detenido:=True;
      estado:=0;
      Result:='True|';
    end
    else
      Result:='False|El proceso ya habia sido detenido|'
  except
    on e:Exception do
      Result:='False|'+e.Message+'|';
  end;
end;

function TSQLWReader.Iniciar: string;
var
  haspObj: OleVariant;
  haspPath, haspResult, haspMessage: string;
  i: Integer;
begin
  try
//    if GSentinelKey <> '' then begin
//      try
//        haspPath:=ExtractFilePath(ParamStr(0));
//        haspObj:=CreateOleObject('HaspDelphiAdapter.HaspAdapter');
//        haspResult:=haspObj.CheckKey(haspPath, GSentinelKey);
//        haspMessage:=ExtraeElemStrSep(haspResult,2,'|');
//        haspResult:=ExtraeElemStrSep(haspResult,1,'|');
//        AgregaLog('HASP CheckKey resultado: '+haspResult);
//        if haspResult <> 'True' then begin
//          AgregaLog('HASP: llave invalida, servicio no iniciado - '+haspMessage);
//          GuardarLog;
//          Result:='False|Llave de seguridad HASP no valida: '+haspMessage+'|';
//          Exit;
//        end;
//      except
//        on e:Exception do begin
//          AgregaLog('HASP: error al verificar llave: '+e.Message);
//          GuardarLog;
//          Result:='False|Error al verificar llave HASP: '+e.Message+'|';
//          Exit;
//        end;
//      end;
//    end
//    else begin
//      AgregaLog('HASP: SentinelKey no configurado en .ini');
//      Result:='False|SentinelKey no configurado en .ini|';
//      Exit;
//    end;

    if (not pSerial.Open) then begin
      if (estado=-1) then begin
        Result:='False|No se han recibido los parametros de inicializacion|';
        Exit;
      end
      else if detenido then
        pSerial.Open:=True;
    end;

    Sleep(100);
    if (WayneFusion='No')or(MapeoFusion='Si') then begin
      ComandoConsola('N'+inttoclavenum(MaxPosCarga,2)+ModoPrecioWayne);
      esperamiliseg(100);
      ComandoConsola('l1');
      esperamiliseg(100);
    end;

    detenido:=False;
    estado:=1;
    Timer1.Enabled:=True;
    numPaso:=0;

    // Descarta comandos de flujo encolados antes del paro; los procesos pendientes los reenvian
    ListaCmnd.Clear;
    StFlu:=0;
    PosFlu:=0;
    IntentosFlu:=0;
    StProtec:=0;
    PosProtec:=0;
    IntentosProtec:=0;
    for i:=1 to MaxPosCarga do with TPosCarga[i] do
      if EspPaso<>0 then begin
        EspPaso:=0;
        EspResultado:=2;
        EspCancela:=true;
      end;

    if SwTipoClb5 or (ConfAdic<>'') then
      FluStd(ConfAdic);

    Result:='True|';
  except
    on e:Exception do
      Result:='False|'+e.Message+'|';
  end;
end;

function TSQLWReader.Shutdown: string;
begin
  if estado>0 then
    Result:='False|El servicio esta en proceso, no fue posible detenerlo|'
  else begin
    ServiceThread.Terminate;
    Result:='True|';
  end;
end;

function TSQLWReader.Terminar: string;
begin
  if estado>0 then
    Result:='False|El servicio no esta detenido, no es posible terminar la comunicacion|'
  else begin
    Timer1.Enabled:=False;
    pSerial.Open:=False;
    LPrecios[1]:=0;
    LPrecios[2]:=0;
    LPrecios[3]:=0;
    LPrecios[4]:=0;
    estado:=-1;
    Result:='True|';
  end;
end;

function TSQLWReader.ObtenerEstado: string;
begin
  Result:='True|'+IntToStr(estado)+'|';
end;

// Guarda la hora del ultimo FLUSTD o FLUACT aplicado
procedure TSQLWReader.RegistraUltimoFlujo(const comando, respuesta: string);
var
  cmd: string;
begin
  cmd := ExtraeElemStrSep(comando, 1, ' ');
  if (respuesta = 'OK') and ((cmd = 'FLUSTD') or (cmd = 'FLUACT')) then
  begin
    UltimoFlujo := cmd;
    HoraUltimoFlujo := Now;
  end;
end;

function TSQLWReader.GuardarLog: string;
begin
  try
    AgregaLog(InfoVersionModulo('UIGASWAYNE'));
    if HoraUltimoFlujo > 0 then
      AgregaLog('Ultimo ' + UltimoFlujo + ': ' + FormatDateTime('dd/mm/yyyy hh:nn:ss', HoraUltimoFlujo))
    else
      AgregaLog('Ultimo FLUSTD/FLUACT: Sin aplicar');
    ListaLog.SaveToFile(rutaLog+'\LogDisp'+FiltraStrNum(FechaHoraToStr(Now))+'.txt');
    GuardarLogPetRes;
    Result:='True|'+rutaLog+'\LogDisp'+FiltraStrNum(FechaHoraToStr(Now))+'.txt|';
  except
    on e:Exception do
      Result:='False|Excepcion: '+e.Message+'|';
  end;
end;

function TSQLWReader.GuardarLogPetRes: string;
begin
  try
    AgregaLogPetRes(InfoVersionModulo('UIGASWAYNE'));
    ListaLogPetRes.SaveToFile(rutaLog+'\LogDispPetRes'+FiltraStrNum(FechaHoraToStr(Now))+'.txt');
    Result:='True|';
  except
    on e:Exception do
      Result:='False|Excepcion: '+e.Message+'|';
  end;
end;

function TSQLWReader.RespuestaComando(msj: string): string;
var
  resp:string;
begin
  try
    if StrToIntDef(msj,-1)=-1 then begin
      Result:='False|Favor de indicar correctamente el numero de folio de comando|';
      Exit;
    end;

    resp:=ResultadoComando(StrToInt(msj));

    if (UpperCase(Copy(resp,1,2))='OK') then begin
      if Length(resp)>2 then
        resp:=copy(resp,3,Length(resp)-2)
      else
        resp:='';
      Result:='True|'+resp;
    end
    else
      Result:='False|'+resp+'|';
  except
    on e:Exception do
      Result:='False|Excepcion: '+e.Message+'|';
  end;
end;

function TSQLWReader.ObtenerLog(r: Integer): string;
var
  i:Integer;
begin
  if r=0 then begin
    Result:='False|No se indico el numero de registros|';
    Exit;
  end;

  if ListaLog.Count<1 then begin
    Result:='False|No hay registros en el log|';
    Exit;
  end;

  i:=ListaLog.Count-(r+1);
  if i<1 then i:=0;

  Result:='True|';

  for i:=i to ListaLog.Count-1 do
    Result:=Result+ListaLog[i]+'|';
end;

function TSQLWReader.ObtenerLogPetRes(r: Integer): string;
var
  i:Integer;
begin
  if r=0 then begin
    Result:='False|No se indico el numero de registros|';
    Exit;
  end;

  if ListaLogPetRes.Count<1 then begin
    Result:='False|No hay registros en el log de peticiones|';
    Exit;
  end;

  i:=ListaLogPetRes.Count-(r+1);
  if i<1 then i:=0;

  Result:='True|';

  for i:=i to ListaLogPetRes.Count-1 do
    Result:=Result+ListaLogPetRes[i]+'|';
end;

function TSQLWReader.ResultadoComando(xFolio: integer): string;
var i:integer;
begin
  try
    Result:='*';
    for i:=1 to 200 do
      if (TabCmnd[i].folio=xfolio)and(TabCmnd[i].SwResp) then begin
        result:=TabCmnd[i].Respuesta;
        Break;
      end;
  except
    on e:Exception do
      AgregaLog('Excepcion ResultadoComando: '+e.Message);
  end;
end;

procedure TSQLWReader.ProcesaLinea;
var lin,ss,rsp,descrsp,saux,
    xestado,xmodo,rsp2          :string;
    simp,spre,sval              :string[20];
    contstop,contact,
    XMANG,XCTE,XVEHI,
    ndig,i,xpos,xcomb,
    xpos2,npos,xpr,xpda         :integer;
    xLista                      :TStrings;
    SwOk                        :boolean;
    ximporte,xvolumen,
    xprecio,xprec,xPorcAdic,
    xvalor,ximpo,xvol           :real;
    segAdic:TDateTime;
begin
  try
    if (minutosLog>0) and (MinutesBetween(Now,horaLog)>=minutosLog) then begin
      horaLog:=Now;
      GuardarLog;
    end;   
    saux:=LineaTimer;
    if LineaTimer='' then
      exit;
    SwEsperaRsp:=false;
    if length(LineaTimer)>3 then begin
      lin:=copy(lineaTimer,2,length(lineatimer)-3);
    end
    else
      lin:=LineaTimer;
    LineaTimer:='';
    if lin='' then
      exit;
    if SwComandoN then begin
      if ContEsperaN>0 then
        dec(ContEsperaN)
      else begin
        SwComandoN:=false;
        if (WayneFusion='No')or(MapeoFusion='Si') then begin
          ComandoConsola('N'+inttoclavenum(MaxPosCarga,2)+ModoPrecioWayne);
          esperamiliseg(100);
        end;
      end;
    end;
    case lin[1] of
     'l':begin
           if lin[2]='1' then
             Timer1.Enabled:=true
           else raise Exception.Create('Error en comunicacion con CONSOLA');
         end;
     'B':begin
           SwComandoB:=true;
           NumPaso:=1; // then begin // pide estatus de todas las bombas
           UltimaLineaTimer:=saux;
           ContEspera:=0;
           ss:=copy(lin,4,length(lin)-3);
           contstop:=0;
           contact:=0;
           if PreciosInicio then
             IniciarPrecios;
           lin:='';xestado:='';xmodo:='';
           for xpos:=1 to length(ss) do if xpos in [1..maxposcarga] then begin
             with TPosCarga[xpos] do begin
               SwCmndB:=true;
               if estatusant<>estatus then begin
                 SwDesp:=false;
                 mensaje:=mensaje+inttostr(estatus);
                 while length(mensaje)>10 do
                   delete(mensaje,1,1);
               end;
               estatusant:=estatus;
               estatus:=StrToIntDef(ss[xpos],0);
               estatusrsp:=estatus;
               if estatus=2 then begin
                 if not swcargando then
                   importeant:=0;
                 swcargando:=true;
                 SwPidiendoTotales:=False;
               end;
               if (estatus=0)and(SwActivo) then begin
                 if (estatusant in [1..10]) then
                   ContDA:=0
                 else
                   inc(ContDA);
                 if ContDA=5 then begin
                   SwActivo:=false;
                 end;
               end
               else if (estatus in [1..10])and(not SwActivo) then begin
                 SwActivo:=true;
               end;
               if TPosCarga[xpos].ModoOpera<>'Normal' then begin
                 if (estatus=1)and(estatusant=2) then begin
                   sw3virtual:=true;
                   horasw3:=now;
                   estatus:=3;
                 end;
                 if (estatus=1)and(sw3virtual) then begin
                   estatus:=3;
                 end;
               end;
               if not (estatus in [2,8]) then
                 swarosmag_stop:=false;
               if SwFINV then begin
                 if estatus=3 then begin
                   ComandoConsola('R'+IntToClaveNum(xpos,2)+'0');
                   esperamiliseg(100);
                 end
                 else SwFinv:=false;
               end;
               case estatus of
                 0:begin
                     if estatusant<>0 then begin
                       for xcomb:=1 to nocomb do
                         AgregaLog('Desconexion de Manguera Pos Carga '+inttostr(xpos)+' / Combustible '+IntToStr(xcomb));
                     end;
                   end;
                 1:begin
                     SwParado:=false;
                     if swprec then
                       swprec:=false;
                     if estatusant<>1 then begin
                       tag:=1;
                       SwArosMag:=false;
                       FinVenta:=0;
                       TipoPago:=0;
                       SwOcc:=false;
                       ContOcc:=0;
                     end;
                     if estatusant=0 then begin
                       for xcomb:=1 to nocomb do
                         AgregaLog('Reconexion de Manguera Pos Carga '+inttostr(xpos)+' / Combustible '+IntToStr(xcomb));
                     end;
                     if ContAdic=1 then
                       ContAdic:=3;
                     if (SwAdic=2) and (ContAdic=3) and (SecondsBetween(segAdic,now)>1) then begin
                       segAdic:=Now;
                       if TAdic31[xpos]>0 then
                         xPorcAdic:=(TAdic31[xpos]/100)
                       else
                         xPorcAdic:=0;
                       if esDiesel then
                         EjecutaComando('OCL '+IntToStr(xpos)+' '+FloatToStr(964.6+xPorcAdic))
                       else
                         EjecutaComando('OCL '+IntToStr(xpos)+' '+FloatToStr(964.5+xPorcAdic));
                       ContAdic:=2;
                     end
                     else if (SwAdic=1) and (ContAdic=3) and (SecondsBetween(segAdic,now)>1) then begin
                       segAdic:=Now;
                       if esDiesel then
                         EjecutaComando('OCL '+IntToStr(xpos)+' 964.60')
                       else
                         EjecutaComando('OCL '+IntToStr(xpos)+' 964.50');
                       ContAdic:=2;
                     end;
                   end;
                   2:begin
                     if ContAdic=1 then begin
                       ContAdic:=0;
                       SwAdic:=0;
                     end;
                   end;
                 8:begin
                     if estatusant<>8 then
                       ContDetenido:=0;
                     if (not SwParado) then begin
                       inc(ContDetenido);
                       if ContDetenido<3 then begin
                         ComandoConsola('G'+inttoclavenum(xpos,2));
                         esperamiliseg(300);
                       end;
                     end;
                   end;
                 9:begin
                     swcargando:=false;
                     importeant:=0;
                     if estatusant=2 then begin
                       ComandoConsola('E'+IntToClaveNum(xpos,2));// STOP
                       esperamiliseg(150);
                     end;
                     if (SwAdic>0) and (ContAdic=3) and (SecondsBetween(segAdic,now)>1) then begin
                       segAdic:=Now;
                       EjecutaComando('DVC '+IntToStr(xpos));
                     end;
                     if ContAdic=2 then
                       ContAdic:=1;
                   end;
               end;
               if estatus in [1,2,3,5,9] then
                 inc(contact)
               else if estatus=8 then
                 inc(contstop);

               if not SwDesHabilitado then begin
                 case estatus of
                   0:xestado:=xestado+'0'; // Sin Comunicacion
                   1:xestado:=xestado+'1'; // Inactivo (Idle)
                   2:xestado:=xestado+'2'; // Cargando (In Use)
                   3:if not swcargando then
                       xestado:=xestado+'3' // Fin de Carga (Used)
                     else
                       xestado:=xestado+'2';
                   5:xestado:=xestado+'5'; // Llamando (Calling)
                   9:xestado:=xestado+'9'; // Autorizado (Calling)
                   8:xestado:=xestado+'8'; // Detenido (Stoped)
                   else xestado:=xestado+'0';
                 end;
               end
               else xestado:=xestado+'7'; // Deshabilitado
             end;
           end;
           LinEstadoGen:=xestado;
           if (contstop>0)and(contact=0) then begin
             if (WayneFusion='No')or(MapeoFusion='Si') then begin
               ComandoConsola('N'+inttoclavenum(MaxPosCarga,2)+ModoPrecioWayne);
               esperamiliseg(100);
             end;
           end;
           // ENLLAVA O DESENLLAVA DISPENSARIOS
           for xpos:=1 to length(ss) do if xpos in [1..MaxPosCarga] then begin
             with TPosCarga[xpos] do if Estatus=1 then begin
               PosProceso:=xpos;
               if RefrescaEnllavados then begin
                 RefrescaEnllavados:=false;
                 SwReinicio:=true;  // Nuevo
                 if (WayneFusion='No')or(MapeoFusion='Si') then begin
                   ComandoConsola('h'+IntToClaveNum(xpos,2)+'00');
                   esperamiliseg(200);
                   ComandoConsola('k'+IntToClaveNum(xpos,2)+'00');
                   esperamiliseg(200);
                   MapeaPosicion(xpos);
                   esperamiliseg(200);
                   exit;
                 end;
               end;
             end;
           end;
           SwReinicio:=false;
           // Avanza los flujos TipoClb=5 con el estatus recien recibido
           if SwTipoClb5 then
             ProcesaFlujos;
           NumPaso:=2;
           if PosicionCargaActual>=MaxPosCarga then
             PosicionCargaActual:=0;
         end;
     'A':begin // pide estatus de una bomba
           xpos:=StrToIntDef(copy(lin,2,2),0);
           if xpos in [1..MaxPosCarga] then begin
             ContEsperaPaso2:=0;
             with TPosCarga[xpos] do begin
               try
                 if estatus<>9 then begin
                   xpda:=StrToIntDef(lin[4],0);
                   if (xpda>0)and(xpda<=4) then
                     PosDispActual:=xpda
                   else if PosDispActual=0 then
                     PosDispActual:=1;
                   xvolumen:=StrToFloat(copy(lin,6,8))/1000;
                   simp:=copy(lin,14+Tdiga[1],8);
                   if WayneFusionV3='Si' then // V3: precio en 6 digitos
                     ndig:=6
                   else
                     ndig:=5;
                   spre:=copy(lin,22+Tdiga[1],ndig-Tdiga[1]);
                   while length(spre)<ndig do
                     spre:=spre+'0';
                   ximporte:=StrToFloat(simp)/1000;
                   xprecio:=StrToFloat(spre)/1000;
                   // V3: importe con 3 o 2 decimales, se elige el mas cercano a volumen*precio
                   if (WayneFusionV3='Si')and(xvolumen>0)and(xprecio>0)and
                      (abs(StrToFloat(simp)/100-xvolumen*xprecio)<abs(ximporte-xvolumen*xprecio)) then
                     ximporte:=StrToFloat(simp)/100;
                   if (WayneFusionV3<>'Si')and(2*xvolumen*xprecio<ximporte) then // ajuste por error en digitos
                     ximporte:=ximporte/10;
                   if AjusteWayne='Si' then begin
                     ximporte:=AjustaFloat(xvolumen*xprecio,2);
                     AgregaLog('Calcula importe 1');
                   end
                   else begin
                     if (ximporte<(xvolumen*xprecio*0.9)) then begin
                       ximporte:=trunc(xvolumen*xprecio*100)/100;
                       AgregaLog('Calcula importe 2');
                     end
                     else begin
                       xvolumen:=ajustafloat(dividefloat(ximporte,xprecio),3);
                     end;
                   end;
                   if swcargando then begin
                     if WayneValidaImporteDespacho<>'Si' then begin
                       importe:=ximporte;
                       volumen:=xvolumen;
                       precio:=xprecio;
                     end
                     else if (ximporte>=importeant-0.1) then begin
                       importe:=ximporte;
                       volumen:=xvolumen;
                       precio:=xprecio;
                     end;
                   end
                   else begin
                     importe:=ximporte;
                     volumen:=xvolumen;
                     precio:=xprecio;
                   end;

                   if (not swAvanzoVenta) and (SwCargando) then begin
                     swAvanzoVenta:=(importe<>importeant) and (SwCargando) and (importe>0) and ((importeant>0) or (importe-importeant<IfThen(xcomb=3,80,40)));
                     AgregaLog(ifthen(swAvanzoVenta,'swAvanzoVenta','NOT')+' Estatus='+IntToStr(Estatus)+' ImporteAnt: '+FloatToStr(importeant)+' Importe: '+FloatToStr(importe));
                   end;

                   if estatus<>2 then
                     SwCargando:=false;

                   if (swAvanzoVenta) and (Estatus in [1,3,5,9]) then begin// EOT
                     swAvanzoVenta:=False;
                     swdesp:=true;
                     SwPidiendoTotales:=True;
                     SwCargaTotales[PosDispActual]:=True;
                   end;
                   
                   if (TPosCarga[xpos].finventa=0) then begin
                     if (Estatus=3) then begin // FIN DE CARGA
//                       ComandoConsola('R'+inttoclavenum(xpos,2)+'0');
//                       esperamiliseg(100);
                       if sw3virtual then begin
                         sw3virtual:=false;
                         finventa:=0;
                         estatus:=1;
                         estatusant:=1;
                       end;
                     end;
                   end;
                   importeant:=importe;
                   CombActual:=CombustibleEnPosicion(xpos,PosDispActual);
                   MangActual:=MangueraEnPosicion(xpos,PosDispActual);
                 end;
               except
                 if estatus<>2 then
                   SwCargando:=false;
               end;
             end;
           end;
         end;
     'C':begin // TOTALES
           ContEsperaPaso5:=0;
           xpos:=StrToIntDef(copy(lin,2,2),0);
           if xpos in [1..MaxPosCarga] then begin
             i:=StrToIntDef(copy(lin,4,1),0);
             with TPosCarga[xpos] do if (i>0)and(i<=nocomb) then begin
               try
                 for xpr:=1 to nocomb do
                   if TPos[xpr]=i then begin
                     TotalLitros[xpr]:=StrToFloat(copy(lin,6,9))/100;
                     if WayneFusion='Si' then
                       if TDigvol[xpr]=1 then
                         TotalLitros[xpr]:=StrToFloat(copy(lin,6,9))/10;
                     SwCargaTotales[i]:=false;
                   end;
               except
               end;
             end;
           end;
         end;
    end;
    if (ListaCmnd.Count>0)and(not SwEsperaRsp) then begin
      ss:=ListaCmnd[0];
      ListaCmnd.Delete(0);
      ComandoConsola(ss);
      exit;
    end;
    if NumPaso=2 then begin  // Checa carga de lecturas
      if PosicionCargaActual<MaxPosCarga then begin
        repeat
          Inc(PosicionCargaActual);
          with TPosCarga[PosicionCargaActual] do if NoComb>0 then begin
            if (estatus<>9)and((estatusant<>estatus)or(estatus in [2,3])or(swcargando)or(SwCargaLectura)) then begin
              SwCargaLectura:=false;
              ComandoConsola('A'+IntToClaveNum(PosicionCargaActual,2)+'00');
              esperamiliseg(100);
              exit;
            end;
          end;
        until (PosicionCargaActual>=MaxPosCarga);
        for xpos:=1 to MaxPosCarga do with TPosCarga[xpos] do if SwMapea then begin
          SwMapea:=false;
          ComandoConsola(ValorMapeo);
          EsperaMiliSeg(1000);
          exit;
        end;
        NumPaso:=3;StEsperaPaso3:=0; ContPaso3:=0;
      end
      else begin
        NumPaso:=3;StEsperaPaso3:=0; ContPaso3:=0;
      end;
    end;
    if (NumPaso=3) then begin
      NumPaso:=4;
      if PosicionCargaActual2>=MaxPosCarga then
        PosicionCargaActual2:=0;
    end;
    if NumPaso=4 then begin // TOTALES
      if PosicionCargaActual2<=MaxPosCarga then begin
        PosicionCargaActual2:=0;
        repeat
          if PosicionCargaActual2=0 then begin
            PosicionCargaActual2:=1;
            PosicionDispenActual:=1;
          end
          else if PosicionDispenActual<TPosCarga[PosicionCargaActual2].NoComb then
            inc(PosicionDispenActual)
          else begin
            Inc(PosicionCargaActual2);
            PosicionDispenActual:=1;
          end;
          if PosicionCargaActual2<=MaxPosCarga then begin
            if PosicionCargaActual2<1 then
              PosicionCargaActual2:=1;
            with TPosCarga[PosicionCargaActual2] do begin
              if SwCargaTotales[PosicionDispenActual] then begin
                ContEsperaPaso5:=0;
                ComandoConsola('C'+IntToClaveNum(PosicionCargaActual2,2)+IntToStr(PosicionDispenActual)+'0');
                esperamiliseg(100);
                exit;
              end;
            end;
          end
          else begin
            NumPaso:=5;
            PrecioCombActual:=0;
          end;
        until (PosicionCargaActual2>MaxPosCarga);
        NumPaso:=0;
        PrecioCombActual:=0;
      end
      else begin
        NumPaso:=0;
        PrecioCombActual:=0;
      end;
    end;
  except
    on e:Exception do
      AgregaLog(e.Message);
  end;
end;

procedure TSQLWReader.pSerialTriggerAvail(CP: TObject;
  Count: Word);
var I:Word;
    C,xbcc:Char;
    xlin:string;
begin
  try
    if ContadorAlarma>=10 then begin
      SwComandoN:=true;
      ContEsperaN:=5;
    end;
    ContadorAlarma:=0;
    Timer1.Enabled:=false;
    try
      for I := 1 to Count do begin
        C:=pSerial.GetChar;
        LineaBuff:=LineaBuff+C;
      end;
      while (not FinLinea)and(Length(LineaBuff)>0) do begin
        c:=LineaBuff[1];
        delete(LineaBuff,1,1);
        Linea:=Linea+C;
        if SwBcc then begin
          FinLinea:=true;
        end;
        if C=idETX then begin
          SwBcc:=true;
        end;
        if (C=idACK)or(c=idNAK) then begin
          FinLinea:=true;
        end;
      end;
      if FinLinea then begin
        LineaTimer:=Linea;
        AgregaLog('R '+LineaTimer);
        Linea:='';
        if length(lineatimer)>3 then begin // valida BCC
          xlin:=copy(lineatimer,2,length(lineatimer)-3);
          xbcc:=lineatimer[length(lineatimer)];
          if xbcc<>CalculaBCC(xlin+#3) then begin
            LineaTimer:=idNak;
          end;
        end;
        SwBcc:=false;
        FinLinea:=false;
        ProcesaLinea;
        LineaTimer:='';
      end;
    finally
      Timer1.Enabled:=true;
    end;
  except
  end;
end;

procedure TSQLWReader.MapeaPosicion(xpos: integer);
var xcomb,xpr:integer;
    ss:string;
begin
  with TPosCarga[xpos] do begin
    SwMapea:=true;
    ss:='g'+IntToClaveNum(xpos,2);
    if length(mapa)=nocomb then begin
      ss:=ss+mapa;
    end
    else begin
      for xpr:=1 to nocomb do
        ss:=ss+IntToStr(CombustibleEnPosicion(xpos,xpr)); 
    end;
    while length(ss)<10 do
      ss:=ss+'0';
    ValorMapeo:=ss;
  end;
end;

function TSQLWReader.CombustibleEnPosicion(xpos,
  xposcarga: integer): integer;
var i:integer;
begin
  with TPosCarga[xpos] do begin
    result:=TComb[1];
    for i:=1 to NoComb do begin
      if TPos[i]=xposcarga then
        result:=TComb[i];
    end;
  end;
end;

procedure TSQLWReader.Timer1Timer(Sender: TObject);
var ss,rsp,str1:string;
    i,xpos,xp,xcomb,xfolio,tag3,
    xcmnd,sumAdi:integer;
    xlimite,
    xprecio:real;
    swok,swerr,swAllTotals:boolean;
begin
  try
    if PrecioFisicoProc>0 then begin
      inc(ContPrecioFisico);
      if ContPrecioFisico>20 then
        PrecioFisicoProc:=0;
    end;
    if PrecioCambioProc>0 then begin
      inc(ContPrecioCambio);
      if ContPrecioCambio>20 then
        PrecioCambioProc:=0;
    end;

    if ContadorAlarma>=10 then begin
      if ContadorAlarma=10 then
        AgregaLog('Desconexion de Dispositivo Error Comunicacion Dispensarios');
    end;

    // Checa comandos
    if SwComandoB then begin
      SwComandoB:=false;
      for xcmnd:=1 to 200 do if (TabCmnd[xcmnd].SwActivo and not TabCmnd[xcmnd].SwResp) then begin
        SwAplicaCmnd:=true;
        rsp:='';
        ss:=ExtraeElemStrSep(TabCmnd[xcmnd].Comando,1,' ');
        AgregaLog(TabCmnd[xcmnd].Comando);
        // PRESET CON FLUJO TipoClb=5: espera, rechazo o flujo por vehiculo
        if ((ss='OCC')or(ss='OCL')) and AtiendeOCCFlujo(xcmnd,rsp) then begin
        end
        // CMND: CERRAR CONSOLA
        else if ss='CERRAR' then begin
          rsp:='OK';
          SwCerrar:=true;
        end
        // ORDENA CARGA DE COMBUSTIBLE
        else if ss='OCC' then begin
          rsp:='OK';
          SnPosCarga:=StrToIntDef(ExtraeElemStrSep(TabCmnd[xcmnd].Comando,2,' '),0);
          xpos:=SnPosCarga;
          if (SnPosCarga in [1..MaxPosCarga]) then begin
            if (TPosCarga[SnPosCarga].estatus in [1,5])or(TPosCarga[SnPosCarga].SwOCC) then begin
              // Valida que se haya aplicado el PRESET
              if TabCmnd[xcmnd].SwNuevo then begin
                TPosCarga[SnPosCarga].SwOCC:=false;
                TabCmnd[xcmnd].SwNuevo:=false;
              end;
              Swerr:=false;
              if (TPosCarga[SnPosCarga].SwOCC) then begin
                if (TPosCarga[SnPosCarga].SwCmndB) then begin
                  if (TPosCarga[SnPosCarga].estatus in [1,5])and(TPosCarga[SnPosCarga].ContOCC>0) then begin
                    TPosCarga[SnPosCarga].SwOCC:=false;
                  end
                  else if (TPosCarga[SnPosCarga].estatus in [1,5])and(TPosCarga[SnPosCarga].ContOCC<=0) then begin
                    rsp:='Error al aplicar PRESET';
                    TPosCarga[SnPosCarga].SwOCC:=false;
                    TPosCarga[SnPosCarga].ContOCC:=0;
                    Swerr:=true;
                  end;
                end
                else SwAplicaCmnd:=false;
              end;
              if (TPosCarga[SnPosCarga].estatus in [1,5])and(not TPosCarga[SnPosCarga].SwOCC)and(not swerr) then begin
                TPosCarga[SnPosCarga].SwOCC:=true;
                TPosCarga[SnPosCarga].SwCmndB:=false;
                if TPosCarga[SnPosCarga].ContOCC=0 then
                  TPosCarga[SnPosCarga].ContOCC:=3
                else begin
                  dec(TPosCarga[SnPosCarga].ContOCC);
                  esperamiliseg(500);
                end;
                SwAplicaCmnd:=false;
                try
                  SnImporte:=StrToFLoat(ExtraeElemStrSep(TabCmnd[xcmnd].Comando,3,' '));
                  rsp:=ValidaCifra(SnImporte,5,2);
                  if rsp='OK' then
                    if (SnImporte<0.01) then
                      SnImporte:=99999;
                except
                  rsp:='Error en Importe';
                end;
                if rsp='OK' then begin
                  xcomb:=StrToIntDef(ExtraeElemStrSep(TabCmnd[xcmnd].Comando,4,' '),0);
                  xp:=PosicionDeCombustible(xpos,xcomb);
                  if xp>0 then begin
                    TPosCarga[SnPosCarga].tipopago:=StrToIntDef(ExtraeElemStrSep(TabCmnd[xcmnd].Comando,5,' '),0);
                    TPosCarga[SnPosCarga].finventa:=StrToIntDef(ExtraeElemStrSep(TabCmnd[xcmnd].Comando,6,' '),0);
                    SnLitros:=0;
                    TPosCarga[SnPosCarga].swarosmag:=false;
                    if rsp='OK' then
                      EnviaPreset(xcomb,rsp);
                  end
                  else rsp:='Combustible no existe en esta posicion';
                end;
              end;
              if (not SwAplicaCmnd)and(rsp<>'OK') then
                 SwAplicaCmnd:=true;
            end
            else rsp:='Posicion de Carga no Disponible';
            if SwAplicaCmnd then
              TPosCarga[SnPosCarga].SwOCC:=false;
          end
          else rsp:='Posicion de Carga no Existe';
        end
        // ORDENA CARGA DE COMBUSTIBLE LITROS
        else if ss='OCL' then begin
          rsp:='OK';
          SnPosCarga:=StrToIntDef(ExtraeElemStrSep(TabCmnd[xcmnd].Comando,2,' '),0);
          xpos:=SnPosCarga;
          if (SnPosCarga in [1..MaxPosCarga]) then begin
            if (TPosCarga[SnPosCarga].estatus in [1,5])or(TPosCarga[SnPosCarga].SwOCC) then begin
              // Valida que se haya aplicado el PRESET
              if TabCmnd[xcmnd].SwNuevo then begin
                TPosCarga[SnPosCarga].SwOCC:=false;
                TabCmnd[xcmnd].SwNuevo:=false;
              end;
              Swerr:=false;
              if (TPosCarga[SnPosCarga].SwOCC) then begin
                if (TPosCarga[SnPosCarga].SwCmndB) then begin
                  if (TPosCarga[SnPosCarga].estatus in [1,5])and(TPosCarga[SnPosCarga].ContOCC>0) then begin
                    TPosCarga[SnPosCarga].SwOCC:=false;
                  end
                  else if (TPosCarga[SnPosCarga].estatus in [1,5])and(TPosCarga[SnPosCarga].ContOCC<=0) then begin
                    rsp:='Error al aplicar PRESET';
                    TPosCarga[SnPosCarga].SwOCC:=false;
                    TPosCarga[SnPosCarga].ContOCC:=0;
                    Swerr:=true;
                  end;
                end
                else SwAplicaCmnd:=false;
              end;
              if (TPosCarga[SnPosCarga].estatus in [1,5])and(not TPosCarga[SnPosCarga].SwOCC)and(not swerr) then begin
                TPosCarga[SnPosCarga].SwOCC:=true;
                TPosCarga[SnPosCarga].SwCmndB:=false;
                if TPosCarga[SnPosCarga].ContOCC=0 then
                  TPosCarga[SnPosCarga].ContOCC:=3
                else begin
                  dec(TPosCarga[SnPosCarga].ContOCC);
                  esperamiliseg(500);
                end;
                SwAplicaCmnd:=false;
                try
                  SnImporte:=0;
                  SnLitros:=StrToFLoat(ExtraeElemStrSep(TabCmnd[xcmnd].Comando,3,' '));
                  rsp:=ValidaCifra(SnLitros,4,2);
                  if rsp='OK' then
                    if (SnLitros<0.1) then
                      rsp:='Valor minimo permitido: 0.1 lts'
                except
                  rsp:='Error en Litros';
                end;
                if rsp='OK' then begin
                  xcomb:=StrToIntDef(ExtraeElemStrSep(TabCmnd[xcmnd].Comando,4,' '),0);
                  xp:=PosicionDeCombustible(xpos,xcomb);
                  if xp>0 then begin
                    TPosCarga[SnPosCarga].tipopago:=StrToIntDef(ExtraeElemStrSep(TabCmnd[xcmnd].Comando,5,' '),0);
                    TPosCarga[SnPosCarga].finventa:=StrToIntDef(ExtraeElemStrSep(TabCmnd[xcmnd].Comando,6,' '),0);
                    TPosCarga[SnPosCarga].swarosmag:=false;
                    if rsp='OK' then
                      EnviaPreset(xcomb,rsp);
                  end
                  else rsp:='Combustible no existe en esta posicion';
                end;
              end;
              if (not SwAplicaCmnd)and(rsp<>'OK') then
                 SwAplicaCmnd:=true;
            end
            else rsp:='Posicion de Carga no Disponible';
            if SwAplicaCmnd then
              TPosCarga[SnPosCarga].SwOCC:=false;
          end
          else rsp:='Posicion de Carga no Existe';
        end
        // ORDENA FIN DE VENTA
        else if ss='FINV' then begin
          rsp:='Ok';
          xpos:=StrToIntDef(ExtraeElemStrSep(TabCmnd[xcmnd].Comando,2,' '),0);
          if (xpos in [1..MaxPosCarga]) then begin
            TPosCarga[xpos].tipopago:=StrToIntDef(ExtraeElemStrSep(TabCmnd[xcmnd].Comando,3,' '),0);
            if (TPosCarga[xpos].Estatus=3)or(TPosCarga[xpos].Estatus=1) then begin // EOT
                TPosCarga[xpos].SwFINV:=true;
                ComandoConsola('R'+IntToClaveNum(xpos,2)+'0');
                esperamiliseg(100);
                if TPosCarga[xpos].sw3virtual then begin
                  TPosCarga[xpos].sw3virtual:=false;
                  TPosCarga[xpos].estatus:=1;
                  TPosCarga[xpos].estatusant:=1;
                  TPosCarga[xpos].finventa:=0;
                end;
            end
            else begin // EOT
              rsp:='Posicion aun no esta en fin de venta: Estat='+inttostr(TPosCarga[xpos].Estatus);
            end;
          end
          else rsp:='Posicion de Carga no Existe';
        end
        // ORDENA ESPERA FIN DE VENTA
        else if ss='EFV' then begin
          xpos:=StrToIntDef(ExtraeElemStrSep(TabCmnd[xcmnd].Comando,2,' '),0);
          rsp:='OK';
          if (xpos in [1..MaxPosCarga]) then
            if (TPosCarga[xpos].Estatus=2) then
              TPosCarga[xpos].finventa:=1
            else rsp:='Posicion debe estar Despachando'
          else rsp:='Posicion de Carga no Existe';
        end
        else if (ss='DVC')or(ss='PARAR') then begin
          rsp:='OK';
          xpos:=strtointdef(ExtraeElemStrSep(TabCmnd[xcmnd].Comando,2,' '),0);
          if xpos in [1..MaxPosCarga] then begin
            if TPosCarga[xpos].PasoPresetVehiculo<>pvLibre then
              CancelaPresetVehiculo(xpos)
            else if (TPosCarga[xpos].estatus in [2,9]) then begin
              ComandoConsola('E'+IntToClaveNum(xpos,2));
              esperamiliseg(500);
              TPosCarga[xpos].SwParado:=true;
              if TPosCarga[xpos].estatus=9 then
                TPosCarga[xpos].tipopago:=0;
            end;
          end;
        end
        else if (ss='REANUDAR') then begin
          rsp:='OK';
          xpos:=strtointdef(ExtraeElemStrSep(TabCmnd[xcmnd].Comando,2,' '),0);
          if xpos in [1..MaxPosCarga] then begin
            ComandoConsola('G'+IntToClaveNum(xpos,2));
            esperamiliseg(200);
            TPosCarga[xpos].SwParado:=false;
          end;
        end
        else if (ss='TOTAL') then begin
          rsp:='OK';
          xpos:=strtointdef(ExtraeElemStrSep(TabCmnd[xcmnd].Comando,2,' '),0);
          SwAplicaCmnd:=False;
          with TPosCarga[xpos] do begin
            if (TabCmnd[xcmnd].SwNuevo) and (not SwPidiendoTotales) then begin
              AgregaLog('TOTALES EN TODAS LAS MANGUERAS');
              SwCargaTotales[1]:=true;
              SwCargaTotales[2]:=true;
              SwCargaTotales[3]:=true;
              SwCargaTotales[4]:=true;
            end
            else begin
              for i:=1 to nocomb do begin
                swAllTotals:=True;
                if SwCargaTotales[i] then begin
                  swAllTotals:=False;
                  Break;
                end;
              end;

              if (SwPidiendoTotales) and (SwCargaTotales[PosDispActual]) and (SwDesp) and (SecondsBetween(Now,TabCmnd[xcmnd].hora)>=3) and (not swAllTotals) then begin
                ToTalLitros[PosDispActual]:=ToTalLitros[PosDispActual]+volumen;
                SwCargaTotales[PosDispActual]:=False;
                swAllTotals:=True;
                SwDesp:=False;
              end;

              if swAllTotals then begin
                rsp:='OK'+FormatFloat('0.000',ToTalLitros[1])+'|'+FormatoMoneda(ToTalLitros[1]*LPrecios[1])+'|'+
                                FormatFloat('0.000',ToTalLitros[2])+'|'+FormatoMoneda(ToTalLitros[2]*LPrecios[2])+'|'+
                                FormatFloat('0.000',ToTalLitros[3])+'|'+FormatoMoneda(ToTalLitros[3]*LPrecios[3])+'|';
                SwAplicaCmnd:=True;
              end;
            end;
          end;
        end
        else if SwTipoClb5 and ((ss='FLUSTD')or(ss='FLUMIN')) then begin
          if StFlu>0 then
            rsp:='Comandos Flu en proceso'
          else begin
            rsp:='OK';
            if ss='FLUSTD' then
              StFlu:=1
            else
              StFlu:=11;
            PosFlu:=0;
            IntentosFlu:=0;
          end;
        end
        else if ss='FLUACT' then begin
          rsp:='OK';
          for xpos:=1 to MaxPosCarga do
            if TPosCarga[xpos].NoComb>0 then
              TPosCarga[xpos].FluAct:=True;
        end
        // CMND: PROGRAMA PROTECCIONES (PROT 1;10;20)
        else if ss='PROT' then begin
          if not SwTipoClb5 then
            rsp:='Protecciones Wayne solo disponibles para TipoClb=5'
          else if StProtec>0 then
            rsp:='Programacion de protecciones en proceso'
          else begin
            ProteccionesWayne:=CodigoProtecciones(ExtraeElemStrSep(TabCmnd[xcmnd].Comando,2,' '));
            StProtec:=1;
            PosProtec:=0;
            IntentosProtec:=0;
            rsp:='OK';
            AgregaLog('Protecciones Wayne registradas con codigo '+IntToStr(ProteccionesWayne));
          end;
        end
        else if ss='FLUSTD' then begin
          if Licencia3Ok then begin
            for xpos:=1 to MaxPosCarga do begin
              TPosCarga[xpos].swAdic:=2;
              TPosCarga[xpos].ContAdic:=3
            end;
            rsp:='OK';
          end
          else
            rsp:='Opcion no Habilitada';
        end
        else if ss='FLUMIN' then begin
          if Licencia3Ok then begin
            for xpos:=1 to MaxPosCarga do begin
              TPosCarga[xpos].swAdic:=1;
              TPosCarga[xpos].ContAdic:=3
            end;
            SwEspMin:=True;
            rsp:='OK';
          end
          else
            rsp:='Opcion no Habilitada';
        end
        else if ss='SIMADI' then begin
          for xpos:=1 to MaxPosCarga do
            TPosCarga[xpos].swAdic:=0;
          rsp:='OK';
        end
        else if SwTipoClb5 and (ss='ESTADI') then begin
          sumAdi:=0;
          for xpos:=1 to MaxPosCarga do
            if TPosCarga[xpos].FluAct or (TPosCarga[xpos].FluActMang<>0) then
              inc(sumAdi);
          if (StFlu=0) and (StProtec=0) and (sumAdi=0) then begin
            rsp:='OK';
            GuardarLog;
          end
          else
            rsp:='Comandos en proceso';
        end
        else if ss='ESTADI' then begin
          sumAdi:=0;
          for xpos:=1 to MaxPosCarga do
            sumAdi:=sumAdi+TPosCarga[xpos].swAdic;

          if sumAdi=0 then begin
            rsp:='OK';
            if SwEspMin then begin
              GuardarLog;
              Detener;
              Shutdown;
              Terminar;
            end;
          end
          else
            rsp:='Comandos en proceso';
        end
        else rsp:='Comando no Soportado o no Existe';
        TabCmnd[xcmnd].SwNuevo:=false;
        if SwAplicaCmnd then begin
          TabCmnd[xcmnd].SwResp:=true;
          TabCmnd[xcmnd].Respuesta:=rsp;
          RegistraUltimoFlujo(TabCmnd[xcmnd].Comando, rsp);
          AgregaLog(LlenaStr(TabCmnd[xcmnd].Comando,'I',40,' ')+' Respuesta: '+TabCmnd[xcmnd].Respuesta);
        end;
      end;
    end;

    // Inicia ciclo ------------------
    if NumPaso>1 then begin
      if NumPaso=2 then begin // si esta en espera de respuesta ACK
        inc(ContEsperaPaso2);     // espera hasta 5 ciclos
        if ContEsperaPaso2>MaxEspera2 then begin
          ContEsperaPaso2:=0;
          LineaTimer:='.A00..';  // de lo contrario provoca un NAK para que continue
          ProcesaLinea;       // el proceso con la siguiente solicitud
          exit;
        end;
      end;
      if NumPaso=4 then begin // si esta en espera de respuesta ACK
        inc(ContEsperaPaso5);     // espera hasta 5 ciclos
        if ContEsperaPaso5>5 then begin
          ContEsperaPaso5:=0;
          LineaTimer:='.C00..';  // de lo contrario provoca un NAK para que continue
          ProcesaLinea;       // el proceso con la siguiente solicitud
          exit;
        end;
      end;
      if NumPaso=5 then begin // si esta en espera de respuesta ACK
        inc(ContEsperaPaso6);     // espera hasta 5 ciclos
        if ContEsperaPaso6>3 then begin
          ContEsperaPaso6:=0;
          LineaTimer:='.a00..';  // de lo contrario provoca un NAK para que continue
          ProcesaLinea;       // el proceso con la siguiente solicitud
          exit;
        end;
      end;
      if (NumPaso=3)and(StEsperaPaso3>0) then begin // si esta en espera de respuesta ACK
        inc(ContEsperaPaso3);
        if (ContEsperaPaso3>MaxEspera31)and(StEsperaPaso3=1) then begin
          LineaTimer:='.h1..';
          ProcesaLinea;       // activa la respuesta automatica
          exit;
        end
        else if ContEsperaPaso3>(MaxEspera3+10) then begin
          ContEsperaPaso3:=0;
          StEsperaPaso3:=2;
          LineaTimer:='.s'+IntToClaveNum(PosProceso,2)+'1..';
          ProcesaLinea;       // el proceso con la siguiente solicitud
          exit;
        end;
      end
      else if (NumPaso=3) then begin
        inc(ContEsperaPaso3);
        if (ContEsperaPaso3>MaxEspera31) then begin
          NumPaso:=1;
          ss:='B00';
          ComandoConsola(ss);
          esperamiliseg(100);
        end;
      end;
      exit;
    end;

    // Espera en el paso 0 hasta que reciba respuesta
    if (NumPaso=1)and(not swreinicio) then begin
      inc(ContEspera);
      if ContEspera<10 then
        exit;
    end;

    NumPaso:=1;
    ContEspera:=0;
    if not SwReinicio then begin
      ss:='B00';
      ComandoConsola(ss);
      esperamiliseg(100);
    end
    else begin
      SwReinicio:=false;
      LineaTimer:=UltimaLineaTimer;
      ProcesaLinea;
    end;
  except
  end;
end;

function TSQLWReader.PosicionDeCombustible(xpos,
  xcomb: integer): integer;
var i:integer;
begin
  with TPosCarga[xpos] do begin
    result:=0;
    if xcomb>0 then begin
      for i:=1 to NoComb do begin
        if TComb[i]=xcomb then
          result:=TPos[i];
      end;
    end
    else result:=1;
  end;
end;

procedure TSQLWReader.EnviaPreset(xcomb: integer;
  var rsp: string);
var xpos:integer;
    swlitros:boolean;
begin
  swlitros:=SnLitros>0.01;
  if not (SnPosCarga in [1..MaxPosCarga]) then
    exit;
  rsp:='OK';
  xpos:=SnPosCarga;
  if not (TPosCarga[xpos].estatus in [1,5,9]) then begin
    rsp:='Posici�n no Disponible';
    exit;
  end;
  if TPosCarga[xpos].SwDesHabilitado then begin
    AgregaLog('Preset no enviado Pos: '+IntToStr(xpos)+' - SwDesHabilitado='+BoolToStr(TPosCarga[xpos].SwDesHabilitado,True));
    rsp:='Posici�n Deshabilitada';
    exit;
  end;
  if TPosCarga[xpos].estatus=9 then begin
    ComandoConsola('E'+IntToClaveNum(xpos,2));
    esperamiliseg(300);
  end;
  if swlitros then
    ComandoConsola(ArmaPreset(xpos,0,SnLitros,xcomb))
  else begin
    TPosCarga[xpos].importe_aros:=SnImporte;
    ComandoConsola(ArmaPreset(xpos,SnImporte,0,xcomb));
  end;
end;

// Arma el comando de preset "s": en litros si xlitros>0.01, de lo contrario en pesos
function TSQLWReader.ArmaPreset(xpos:integer;ximporte,xlitros:real;
  xcomb:integer):string;
var ss,sval:string;
    i,ndig,nc:integer;
begin
  if SoportaSeleccionProducto<>'Si' then
    xcomb:=0;
  sval:='';
  ss:='s'+IntToClaveNum(xpos,2);
  if xlitros<=0.01 then begin // pesos
    ss:=ss+'0';
    ss:=ss+IntToStr(TPosCarga[xpos].TPrec[1]);   // 1-contado 0,2-credito
    if DecimalesPresetWayne=0 then
      sval:=FiltraStrNum(FormatFloat('00000000',ximporte))
    else if DecimalesPresetWayne=1 then
      sval:=FiltraStrNum(FormatFloat('0000000.0',ximporte))
    else if DecimalesPresetWayne=2 then
      sval:=FiltraStrNum(FormatFloat('000000.00',ximporte))
    else if DecimalesPresetWayne=3 then
      sval:=FiltraStrNum(FormatFloat('00000.000',ximporte))
    else begin
      sval:=FiltraStrNum(FormatFloat('000000.00',ximporte));
      if TPosCarga[xpos].tdigpreset[1]>=0 then
        ndig:=TPosCarga[xpos].tdigpreset[1]
      else
        ndig:=TPosCarga[xpos].tdiga[1];
      if ndig>0 then begin
        sval:=IntToClaveNum(0,ndig)+sval;
        sval:=copy(sval,1,8);
      end;
    end;
    ss:=ss+sval;
  end
  else begin // litros
    ss:=ss+'1';
    ss:=ss+IntToStr(TPosCarga[xpos].TPrec[1]);   // 1-contado 0,2-credito
    case DecimalesPresetWayneLitros of
      1:sval:=FiltraStrNum(FormatFloat('0000000.0',xlitros)); //saux:='0000000.0';
      2:sval:=FiltraStrNum(FormatFloat('000000.00',xlitros)); //saux:='000000.00';
      3:sval:=FiltraStrNum(FormatFloat('00000.000',xlitros)); //saux:='00000.000';
      4:sval:=FiltraStrNum(FormatFloat('0000.0000',xlitros)); //saux:='0000.0000';
    end;
    ss:=ss+sval;
  end;
  if xcomb>0 then begin
    nc:=TPosCarga[xpos].NoComb;
    i:=0;
    repeat
      inc(i);
    until (CombustibleEnPosicion(xpos,i)=xcomb)or(i>nc);
    if i>nc then
      ss:=ss+'0'+'0'
    else
      ss:=ss+inttostr(i)+'0';
  end
  else
    ss:=ss+'0'+'0';
  Result:=ss;
end;

function TSQLWReader.MangueraEnPosicion(xpos,
  xposcarga: integer): integer;
var i:integer;
begin
  with TPosCarga[xpos] do begin
    result:=TComb[1];
    for i:=1 to NoComb do begin
      if TPos[i]=xposcarga then
        result:=TMang[i];
    end;
  end;
end;

procedure TSQLWReader.IniciarPrecios;
var
  xpos,i:Integer;
  ss:String;
begin
  for i:=1 to 4 do begin
    if ValidaCifra(LPrecios[i],2,2)='OK' then begin
      if WayneFusion='No' then begin
        ComandoConsola('a'+IntToStr(i)+TierLavelWayne+'1'+'0'+IntToClaveNum(Trunc(LPrecios[i]*100+0.5),4)); // contado
        EsperaMiliSeg(300);
        ComandoConsola('a'+IntToStr(i)+TierLavelWayne+'0'+'0'+IntToClaveNum(Trunc(LPrecios[i]*100+0.5),4)); // credito
        EsperaMiliSeg(300);
      end
      else begin
        ComandoConsola('a'+IntToStr(i)+TierLavelWayne+'1'+'0'+PrecioFusion(LPrecios[i])); // contado
        esperamiliseg(300);
        ComandoConsola('a'+IntToStr(i)+TierLavelWayne+'0'+'0'+PrecioFusion(LPrecios[i]));  // credito
        esperamiliseg(300);
      end;
    end;
  end;
  PreciosInicio:=False;
end;

procedure TSQLWReader.GuardaLogComandos;
var
  i:Integer;
begin
  try
    ListaComandos.Clear;
    for i:=1 to 200 do begin
      with TabCmnd[i] do begin
        if SwActivo then
          ListaComandos.Add(FechaHoraExtToStr(hora)+' Folio: '+IntToClaveNum(folio,3)+' Comando: '+Comando);
      end;      
    end;
    ListaComandos.SaveToFile(rutaLog+'\LogDispComandos'+FiltraStrNum(FechaHoraToStr(Now))+'.txt');
  except
    on e:Exception do
      Exception.Create('GuardaLogComandos: '+e.Message);
  end;

end;

function TSQLWReader.ExtraeElemStrEnter(xstr: string;
  ind: word): string;
var i,cont,nc:word;
    ss:string;
begin
  xstr:=xstr+' ';
  cont:=1;ss:='';
  i:=1;nc:=length(xstr);
  while (cont<ind)and(i<nc) do begin
    if (xstr[i]=#13)and(xstr[i+1]=#10) then begin
      inc(i);
      inc(cont);
    end;
    inc(i);
  end;
  while (i<nc) do begin
    if (xstr[i]=#13)and(xstr[i+1]=#10) then
      i:=nc
    else ss:=ss+xstr[i];
    inc(i);
  end;
  result:=limpiastr(ss);
end;

function TSQLWReader.NoElemStrEnter(xstr: string): word;
var i,cont,nc:word;
begin
  xstr:=xstr+' ';
  cont:=1;
  i:=1;nc:=length(xstr);
  while (i<nc) do begin
    if (xstr[i]=#13)and(xstr[i+1]=#10) then begin
      inc(i);
      inc(cont);
    end;
    inc(i);
  end;
  result:=cont;
end;

function TSQLWReader.FluMin: string;
begin
  if Licencia3Ok then begin
    try
      Result:='True|'+IntToStr(EjecutaComando('FLUMIN'));
    except
      on e:Exception do
        Result:='False|Error FLUMIN: '+e.Message;
    end;
  end
  else
    Result:='False|Licencia CVL7 invalida';
end;

function TSQLWReader.FluStd(msj: string): string;
var
  i:Integer;
  flujo:Double;
  config:TIniFile;  
begin
  if Licencia3Ok then begin
    try
      // En TipoClb=5 FLUSTD solo activa el flujo; ConfAdic se actualiza con FLUACT
      if SwTipoClb5 then begin
        AgregaLog('FLUSTD TipoClb='+TipoClb);
        Result:='True|'+IntToStr(EjecutaComando('FLUSTD'))+'|';
        Exit;
      end;

      AgregaLog('MensajeX: '+msj);

      config:= TIniFile.Create(ExtractFilePath(ParamStr(0)) +'PDISPENSARIOS.ini');
      config.WriteString('CONF','ConfAdic',msj);
      config:=nil;

      for i:=1 to NoElemStrSep(msj,';') do begin
        flujo:=StrToFloatDef(ExtraeElemStrSep(msj,i,';'),0);
        if flujo>0 then begin
          TAdic31[i]:=flujo;
          AgregaLog('Flu Pos '+IntToStr(i)+': '+FloatToStr(TAdic31[i]));
        end;
      end;

      Result:='True|'+IntToStr(EjecutaComando('FLUSTD'))+'|';
    except
      on e:Exception do
        Result:='False|Error FLUSTD: '+e.Message+'|';
    end;
  end
  else
    Result:='False|Licencia CVL7 invalida|';
end;

function TSQLWReader.FluAct(msj: string): string;
var
  i,j,k,xpos,xmang,porcentaje:Integer;
  porComb:array[1..2] of Integer;   // 1 = gasolina, 2 = diesel
  elemento,mangueras,valor:string;
  existe:Boolean;
begin
  if not Licencia3Ok then begin
    Result:='False|Licencia CVL7 invalida|';
    Exit;
  end;
  if not SwTipoClb5 then begin
    Result:='False|FLUACT solo disponible para TipoClb=5|';
    Exit;
  end;
  try
    AgregaLog('TipoClb: '+TipoClb+', Mensaje FLUACT: '+msj);
    if Trim(msj)='' then
      raise Exception.Create('Favor de indicar posiciones y porcentajes');
    if Pos(':',msj)=0 then begin
      // Por combustible: gasolina;diesel. Gasolina = combustibles 1 y 2, diesel = combustible 3
      if NoElemStrSep(msj,';')>2 then
        raise Exception.Create('FLUACT requiere porcentaje de gasolina y diesel (gasolina;diesel)');
      porComb[1]:=-1;
      porComb[2]:=-1;
      for j:=1 to NoElemStrSep(msj,';') do begin
        valor:=Trim(ExtraeElemStrSep(msj,j,';'));
        if valor='' then Continue;   // combustible omitido conserva su porcentaje
        porcentaje:=StrToIntDef(valor,-1);
        if (Length(valor)<>1) or (porcentaje<0) or (porcentaje>9) then
          raise Exception.Create('Porcentaje FLUACT debe ser un digito de 0 a 9');
        porComb[j]:=porcentaje;
      end;
      AgregaLog('FLUACT Gasolina: '+IntToStr(porComb[1])+', Diesel: '+IntToStr(porComb[2]));
      for xpos:=1 to MaxPosCarga do
        with TPosCarga[xpos] do begin
          if NoComb=0 then Continue;
          for k:=1 to NoComb do begin
            xmang:=TMang[k];
            if not (xmang in [1..3]) then Continue;
            if TComb[k]=3 then
              porcentaje:=porComb[2]
            else
              porcentaje:=porComb[1];
            if porcentaje<0 then Continue;
            TAdicf[xpos,xmang]:=porcentaje;
            FluActPendiente[xmang]:=True;
            FluActConfigurado[xmang]:=True;
          end;
          AgregaLog('Pos: '+IntToStr(xpos)+' Flu1: '+IntToStr(TAdicf[xpos,1])+', Flu2: '+
            IntToStr(TAdicf[xpos,2])+', Flu3: '+IntToStr(TAdicf[xpos,3]));
        end;
      GuardaFlujoBase;
      Result:='True|'+IntToStr(EjecutaComando('FLUACT'))+'|';
      Exit;
    end;
    // Por posicion: valida todo el mensaje antes de modificar la configuracion en uso
    for i:=1 to NoElemStrSep(msj,';') do begin
      elemento:=Trim(ExtraeElemStrSep(msj,i,';'));
      if elemento='' then Continue;
      xpos:=StrToIntDef(Trim(ExtraeElemStrSep(elemento,1,':')),-1);
      if (xpos<1) or (xpos>MaximoDePosiciones) then
        raise Exception.Create('Posicion FLUACT no valida en ['+elemento+']');
      mangueras:=ExtraeElemStrSep(elemento,2,':');
      if (Trim(mangueras)='') or (NoElemStrSep(mangueras,',')>3) then
        raise Exception.Create('FLUACT requiere de 1 a 3 mangueras');
      for j:=1 to 3 do begin
        valor:=Trim(ExtraeElemStrSep(mangueras,j,','));
        if valor<>'' then begin
          porcentaje:=StrToIntDef(valor,-1);
          if (Length(valor)<>1) or (porcentaje<0) or (porcentaje>9) then
            raise Exception.Create('Porcentaje FLUACT debe ser un digito de 0 a 9');
        end;
      end;
    end;
    for i:=1 to NoElemStrSep(msj,';') do begin
      elemento:=Trim(ExtraeElemStrSep(msj,i,';'));
      if elemento='' then Continue;
      xpos:=StrToInt(Trim(ExtraeElemStrSep(elemento,1,':')));
      // Solo posiciones registradas en INITIALIZE
      if (xpos>MaxPosCarga) or (TPosCarga[xpos].NoComb=0) then begin
        AgregaLog('FLUACT ignora posicion no registrada en INITIALIZE: '+IntToStr(xpos));
        Continue;
      end;
      mangueras:=ExtraeElemStrSep(elemento,2,':');
      with TPosCarga[xpos] do
        for j:=1 to 3 do begin
          valor:=Trim(ExtraeElemStrSep(mangueras,j,','));
          if valor='' then Continue;   // manguera omitida conserva su porcentaje
          existe:=false;
          for k:=1 to NoComb do
            if TMang[k]=j then
              existe:=true;
          if not existe then begin
            AgregaLog('FLUACT ignora manguera inexistente Pos: '+IntToStr(xpos)+' Manguera: '+IntToStr(j));
            Continue;
          end;
          TAdicf[xpos,j]:=StrToInt(valor);
          FluActPendiente[j]:=True;
          FluActConfigurado[j]:=True;
        end;
      AgregaLog('Flu1: '+IntToStr(TAdicf[xpos,1])+', Flu2: '+IntToStr(TAdicf[xpos,2])+
        ', Flu3: '+IntToStr(TAdicf[xpos,3]));
    end;
    GuardaFlujoBase;
    Result:='True|'+IntToStr(EjecutaComando('FLUACT'))+'|';
  except
    on e:Exception do begin
      AgregaLog('Error FLUACT: '+e.Message);
      Result:='False|Error FLUACT: '+e.Message+'|';
    end;
  end;
end;

procedure TSQLWReader.CargaFlujoBase(const texto: string);
var
  valores:array[1..MaximoDePosiciones,1..3] of Integer; // -1 = sin valor
  porComb:array[1..2] of Integer;                       // 1 = gasolina, 2 = diesel
  xpos,xmang,i,j,cantidad,porcentaje:integer;
  elemento,mangueras,valor:string;
begin
  for xpos:=1 to MaximoDePosiciones do
    for j:=1 to 3 do
      valores[xpos,j]:=-1;
  if Trim(texto)='' then
    raise Exception.Create('ConfAdic no contiene porcentajes para TipoClb=5');

  if Pos(':',texto)>0 then begin
    // Por posicion: pos:m1,m2,m3;pos:m1,m2,m3 (el indice es el numero de manguera)
    for i:=1 to NoElemStrSep(texto,';') do begin
      elemento:=Trim(ExtraeElemStrSep(texto,i,';'));
      if elemento='' then Continue;
      xpos:=StrToIntDef(Trim(ExtraeElemStrSep(elemento,1,':')),-1);
      if (xpos<1) or (xpos>MaximoDePosiciones) then
        raise Exception.Create('ConfAdic: posicion no valida en ['+elemento+']');
      if (xpos>MaxPosCarga) or (TPosCarga[xpos].NoComb=0) then begin
        AgregaLog('ConfAdic FLUACT ignora posicion no registrada en INITIALIZE: '+IntToStr(xpos));
        Continue;
      end;
      mangueras:=ExtraeElemStrSep(elemento,2,':');
      cantidad:=NoElemStrSep(mangueras,',');
      if (Trim(mangueras)='') or (cantidad>3) then
        raise Exception.Create('ConfAdic requiere de 1 a 3 porcentajes Pos: '+IntToStr(xpos));
      for j:=1 to cantidad do begin
        valor:=Trim(ExtraeElemStrSep(mangueras,j,','));
        if valor='' then Continue;   // manguera sin porcentaje
        porcentaje:=StrToIntDef(valor,-1);
        if (Length(valor)<>1) or (porcentaje<0) or (porcentaje>9) then
          raise Exception.Create('ConfAdic: porcentaje no valido Pos: '+IntToStr(xpos)+
            ' Manguera: '+IntToStr(j));
        valores[xpos,j]:=porcentaje;
      end;
    end;
  end
  else begin
    // Por combustible: gasolina;diesel. Gasolina = combustibles 1 y 2, diesel = combustible 3
    cantidad:=NoElemStrSep(texto,';');
    if cantidad>2 then
      raise Exception.Create('ConfAdic requiere porcentaje de gasolina y diesel (gasolina;diesel)');
    porComb[1]:=-1;
    porComb[2]:=-1;
    for j:=1 to cantidad do begin
      valor:=Trim(ExtraeElemStrSep(texto,j,';'));
      if valor='' then Continue;   // combustible sin porcentaje
      porcentaje:=StrToIntDef(valor,-1);
      if (Length(valor)<>1) or (porcentaje<0) or (porcentaje>9) then begin
        if j=1 then
          raise Exception.Create('ConfAdic: porcentaje no valido para gasolina')
        else
          raise Exception.Create('ConfAdic: porcentaje no valido para diesel');
      end;
      porComb[j]:=porcentaje;
    end;
    for xpos:=1 to MaxPosCarga do
      with TPosCarga[xpos] do
        for i:=1 to NoComb do
          if TMang[i] in [1..3] then begin
            if TComb[i]=3 then
              valores[xpos,TMang[i]]:=porComb[2]
            else
              valores[xpos,TMang[i]]:=porComb[1];
          end;
  end;

  // Toda manguera inicializada debe tener porcentaje antes de aplicar cualquier valor
  for xpos:=1 to MaxPosCarga do
    for i:=1 to TPosCarga[xpos].NoComb do begin
      xmang:=TPosCarga[xpos].TMang[i];
      if not (xmang in [1..3]) then
        raise Exception.Create('Manguera no valida para FLUACT Pos: '+IntToStr(xpos));
      if valores[xpos,xmang]<0 then
        raise Exception.Create('Falta porcentaje en ConfAdic Pos: '+IntToStr(xpos)+
          ' Manguera: '+IntToStr(xmang));
    end;

  for xpos:=1 to MaxPosCarga do
    with TPosCarga[xpos] do begin
      for xmang:=1 to 3 do begin
        TAdicf[xpos,xmang]:=0;
        FluActConfigurado[xmang]:=False;
      end;
      for i:=1 to NoComb do begin
        xmang:=TMang[i];
        TAdicf[xpos,xmang]:=valores[xpos,xmang];
        FluActConfigurado[xmang]:=True;
        AgregaLog('Base FLUACT cargada en memoria desde ConfAdic Pos: '+IntToStr(xpos)+
          ' Manguera: '+IntToStr(xmang)+' Porcentaje: '+IntToStr(valores[xpos,xmang]));
      end;
    end;
end;

procedure TSQLWReader.GuardaFlujoBase;
var
  config:TIniFile;
  xpos,xmang,i,maxMang,c:integer;
  porComb:array[1..2] of Integer;   // 1 = gasolina, 2 = diesel
  uniforme:Boolean;
  texto,mangueras:string;
begin
  porComb[1]:=-1;
  porComb[2]:=-1;
  uniforme:=true;
  for xpos:=1 to MaxPosCarga do
    with TPosCarga[xpos] do
      for i:=1 to NoComb do begin
        if (not (TMang[i] in [1..3])) or (not FluActConfigurado[TMang[i]]) then begin
          AgregaLog('ConfAdic no se actualiza, falta porcentaje Pos: '+IntToStr(xpos)+
            ' Manguera: '+IntToStr(TMang[i]));
          Exit;
        end;
        if TComb[i]=3 then c:=2 else c:=1;
        if porComb[c]<0 then
          porComb[c]:=TAdicf[xpos,TMang[i]]
        else if porComb[c]<>TAdicf[xpos,TMang[i]] then
          uniforme:=false;
      end;

  texto:='';
  if uniforme then begin
    // Por combustible: gasolina;diesel (vacio = combustible inexistente)
    if porComb[1]>=0 then
      texto:=IntToStr(porComb[1]);
    if porComb[2]>=0 then
      texto:=texto+';'+IntToStr(porComb[2]);
  end
  else for xpos:=1 to MaxPosCarga do
    // Por posicion: pos:m1,m2,m3 (vacio = manguera inexistente)
    with TPosCarga[xpos] do begin
      if NoComb=0 then Continue;
      maxMang:=0;
      for i:=1 to NoComb do
        if TMang[i]>maxMang then
          maxMang:=TMang[i];
      mangueras:='';
      for xmang:=1 to maxMang do begin
        if xmang>1 then
          mangueras:=mangueras+',';
        for i:=1 to NoComb do
          if TMang[i]=xmang then begin
            mangueras:=mangueras+IntToStr(TAdicf[xpos,xmang]);
            Break;
          end;
      end;
      if texto<>'' then
        texto:=texto+';';
      texto:=texto+IntToStr(xpos)+':'+mangueras;
    end;
  if texto='' then
    Exit;

  config:=TIniFile.Create(ExtractFilePath(ParamStr(0))+'PDISPENSARIOS.ini');
  try
    config.WriteString('CONF','ConfAdic',texto);
  finally
    config.Free;
  end;
  ConfAdic:=texto;
  AgregaLog('ConfAdic actualizado desde FLUACT: '+texto);
end;

// Los comandos de flujo se envian en cola, uno por cada respuesta de la consola
procedure TSQLWReader.EncolaComando(ss: string);
begin
  ListaCmnd.Add(ss);
end;

// Preset especial: se envia, y al verse autorizado se cancela con "E"
procedure TSQLWReader.IniciaEspecial(xpos: integer; xvalor: real);
begin
  with TPosCarga[xpos] do begin
    EspValor:=xvalor;
    EspPaso:=1;
    EspResultado:=0;
    EspIntentos:=0;
    EspHora:=Now;
  end;
  EnviaEspecial(xpos);
end;

// Decimales del importe que ArmaPreset descarta segun DecimalesPresetWayne y el digito de ajuste
function TSQLWReader.DecimalesPerdidosPreset(xpos: integer): integer;
begin
  case DecimalesPresetWayne of
    0:Result:=2;
    1:Result:=1;
    2,3:Result:=0;
  else
    if TPosCarga[xpos].tdigpreset[1]>=0 then
      Result:=TPosCarga[xpos].tdigpreset[1]
    else
      Result:=TPosCarga[xpos].tdiga[1];
    if Result<0 then
      Result:=0;
  end;
end;

procedure TSQLWReader.EnviaEspecial(xpos: integer);
var
  perdidos:integer;
begin
  with TPosCarga[xpos] do begin
    inc(EspIntentos);
    EspHoraCmnd:=Now;
    perdidos:=DecimalesPerdidosPreset(xpos);
    if perdidos>0 then
      AgregaLog('Advertencia preset especial Posicion '+IntToClaveNum(xpos,2)+': DecimalesPresetWayne='+
        IntToStr(DecimalesPresetWayne)+' y digito de ajuste de preset descartan '+IntToStr(perdidos)+
        ' decimal(es) de $'+FormatFloat('0.00',EspValor)+'; el modulo puede no reconocer el valor y '+
        'el resultado se reporta solo por la autorizacion de la posicion');
    AgregaLog('Preset especial Posicion '+IntToClaveNum(xpos,2)+' $'+FormatFloat('0.00',EspValor)+
      ' Intento '+IntToStr(EspIntentos));
    EncolaComando(ArmaPreset(xpos,EspValor,0,0));
  end;
end;

procedure TSQLWReader.TerminaEspecial(xpos: integer; xok: boolean);
begin
  with TPosCarga[xpos] do begin
    EspPaso:=0;
    if xok then begin
      EspResultado:=1;
      AgregaLog('Preset especial aplicado Posicion '+IntToClaveNum(xpos,2)+' $'+FormatFloat('0.00',EspValor));
    end
    else begin
      EspResultado:=2;
      AgregaLog('Error preset especial Posicion '+IntToClaveNum(xpos,2)+' $'+FormatFloat('0.00',EspValor)+
        ' Estatus: '+IntToStr(estatus));
    end;
  end;
end;

procedure TSQLWReader.ProcesaEspecial(xpos: integer);
begin
  with TPosCarga[xpos] do begin
    if SecondsBetween(Now,EspHora)>=SegLimiteEsp then begin
      if estatus in [2,9] then begin
        EncolaComando('E'+IntToClaveNum(xpos,2));
        SwParado:=true;
      end;
      TerminaEspecial(xpos,false);
      Exit;
    end;
    case EspPaso of
      1:if estatus in [2,8,9] then begin
          // La posicion recibio el preset; se cancela la autorizacion
          EncolaComando('E'+IntToClaveNum(xpos,2));
          SwParado:=true;
          EspPaso:=2;
          EspHoraCmnd:=Now;
        end
        else if (estatus in [1,5]) and (SecondsBetween(Now,EspHoraCmnd)>=SegReintentoEsp) then begin
          if EspIntentos>=MaxIntentosEsp then
            TerminaEspecial(xpos,false)
          else
            EnviaEspecial(xpos);
        end;
      2:if not (estatus in [2,9]) then
          TerminaEspecial(xpos,true)
        else if SecondsBetween(Now,EspHoraCmnd)>=SegReintentoEsp then begin
          EncolaComando('E'+IntToClaveNum(xpos,2));
          EspHoraCmnd:=Now;
        end;
    end;
  end;
end;

// Resuelve OCC/OCL en TipoClb=5. Regresa True si el comando fue atendido aqui:
// se pospone mientras hay preset especial, se rechaza durante flujo por vehiculo
// o inicia el flujo por vehiculo cuando la cantidad trae 5 decimales.
function TSQLWReader.AtiendeOCCFlujo(xcmnd: integer; var rsp: string): boolean;
var
  xpos,xcomb,xflujo:integer;
  cantidad,decimales:string;
  xvalor,xpesos,xlitros:real;
  swlitros:boolean;
begin
  Result:=false;
  if not SwTipoClb5 then
    Exit;
  with TabCmnd[xcmnd] do begin
    xpos:=StrToIntDef(ExtraeElemStrSep(Comando,2,' '),0);
    if not (xpos in [1..MaxPosCarga]) then
      Exit;
    if TPosCarga[xpos].SwOCC then
      Exit;
    if TPosCarga[xpos].PasoPresetVehiculo<>pvLibre then begin
      rsp:='Posicion de Carga no Disponible';
      AgregaLog('Preset no enviado Pos: '+IntToStr(xpos)+' - PasoPresetVehiculo='+IntToStr(TPosCarga[xpos].PasoPresetVehiculo));
      Result:=true;
      Exit;
    end;
    if (TPosCarga[xpos].EspPaso<>0) or (TPosCarga[xpos].FluActMang<>0) then begin
      // Registra una sola vez por espera
      if not TPosCarga[xpos].LogPresetEsp then begin
        TPosCarga[xpos].LogPresetEsp:=true;
        AgregaLog('Preset no enviado Pos: '+IntToStr(xpos)+' - EspPaso='+IntToStr(TPosCarga[xpos].EspPaso)+
          ' FluActMang='+IntToStr(TPosCarga[xpos].FluActMang));
      end;
      SwAplicaCmnd:=false;
      Result:=true;
      Exit;
    end;
    TPosCarga[xpos].LogPresetEsp:=false;
    cantidad:=ExtraeElemStrSep(Comando,3,' ');
    decimales:=ExtraeElemStrSep(cantidad,2,'.');
    if not (FlujoPorVehiculo and (Length(decimales)=5)) then
      Exit;
    Result:=true;
    swlitros:=ExtraeElemStrSep(Comando,1,' ')='OCL';
    with TPosCarga[xpos] do begin
      if not (estatus in [1,5]) then begin
        rsp:='Posicion de Carga no Disponible';
        Exit;
      end;
      if SwDesHabilitado then begin
        rsp:='Posicion Deshabilitada';
        AgregaLog('Preset no enviado Pos: '+IntToStr(xpos)+' - SwDesHabilitado='+BoolToStr(SwDesHabilitado,True));
        Exit;
      end;
      // Decimales: 2 de la cantidad y 3 del flujo; el 3er decimal es el flujo (123 = flujo 0)
      if Copy(decimales,3,3)='123' then
        xflujo:=0
      else
        xflujo:=StrToIntDef(decimales[3],0);
      xvalor:=StrToFloatDef(Copy(cantidad,1,Length(cantidad)-3),-1);
      xpesos:=0;
      xlitros:=0;
      if swlitros then begin
        rsp:=ValidaCifra(xvalor,4,2);
        if (rsp='OK') and (xvalor<0.1) then
          rsp:='Valor minimo permitido: 0.1 lts';
        xlitros:=xvalor;
      end
      else begin
        rsp:=ValidaCifra(xvalor,5,2);
        if (rsp='OK') and (xvalor<0.01) then
          xvalor:=99999;
        xpesos:=xvalor;
      end;
      if rsp<>'OK' then
        Exit;
      xcomb:=StrToIntDef(ExtraeElemStrSep(Comando,4,' '),0);
      tipopago:=StrToIntDef(ExtraeElemStrSep(Comando,5,' '),0);
      finventa:=StrToIntDef(ExtraeElemStrSep(Comando,6,' '),0);
      swarosmag:=false;
      rsp:=IniciaPresetVehiculo(xpos,xcomb,xflujo,xpesos,xlitros);
    end;
  end;
end;

function TSQLWReader.IniciaPresetVehiculo(xpos, xcomb, xflujo: integer;
  xpesos, xlitros: real): string;
var
  i,k,xmang:integer;
begin
  Result:='OK';
  with TPosCarga[xpos] do begin
    k:=0;
    for i:=1 to NoComb do
      if TComb[i]=xcomb then
        k:=i;
    if k=0 then begin
      Result:='Combustible no existe en esta posicion';
      Exit;
    end;
    xmang:=TMang[k];
    if not (xmang in [1..3]) then begin
      Result:='Manguera no valida para flujo por vehiculo';
      Exit;
    end;
    if not FluActConfigurado[xmang] then begin
      Result:='Falta porcentaje de flujo en ConfAdic para esta manguera';
      Exit;
    end;
    swflujovehiculo:=true;
    flujovehiculo:=xflujo;
    MangPresetVehiculo:=xmang;
    CombPresetVehiculo:=xcomb;
    PesosPresetVehiculo:=xpesos;
    LitrosPresetVehiculo:=xlitros;
    ValorFlujoOriginal:=(80000+xpos*100+xmang*10+TAdicf[xpos,xmang])/100;
    AgregaLog('Flujo vehiculo Pos: '+IntToStr(xpos)+' Manguera: '+IntToStr(xmang)+
      ' Flujo: '+IntToStr(xflujo)+' Flujo original: '+FormatFloat('0.00',ValorFlujoOriginal));
    IniciaEspecial(xpos,(80000+xpos*100+xmang*10+xflujo)/100);
    PasoPresetVehiculo:=pvEsperaEspecial;
    HoraPresetVehiculo:=Now;
  end;
end;

procedure TSQLWReader.CancelaPresetVehiculo(xpos: integer);
begin
  with TPosCarga[xpos] do begin
    // La restauracion del flujo original no se interrumpe
    if PasoPresetVehiculo in [pvRestaura,pvEsperaRestauracion] then begin
      AgregaLog('DVC con restauracion de flujo en proceso Pos: '+IntToStr(xpos));
      Exit;
    end;
    if PasoPresetVehiculo=pvEsperaEspecial then
      EspPaso:=0;
    PasoPresetVehiculo:=pvCancelacion;
    HoraPresetVehiculo:=Now;
    HoraCmndVehiculo:=Now;
    if estatus in [2,9] then begin
      EncolaComando('E'+IntToClaveNum(xpos,2));
      SwParado:=true;
      if estatus=9 then
        tipopago:=0;
    end;
    AgregaLog('Flujo vehiculo cancelado; restauracion pendiente Pos: '+IntToStr(xpos));
  end;
end;

procedure TSQLWReader.ProcesaPresetVehiculo(xpos: integer);
var
  pasoAnterior:integer;
begin
  with TPosCarga[xpos] do begin
    if PasoPresetVehiculo in [pvLibre,pvError] then
      Exit;
    if (PasoPresetVehiculo in pvConTiempo) and
       (SecondsBetween(Now,HoraPresetVehiculo)>=SegLimiteEsp) then begin
      PasoPresetVehiculo:=pvError;
      EspPaso:=0;
      if estatus in [2,9] then begin
        EncolaComando('E'+IntToClaveNum(xpos,2));
        SwParado:=true;
      end;
      AgregaLog('Error flujo vehiculo Pos: '+IntToStr(xpos)+
        ': tiempo agotado en secuencia de venta/restauracion, requiere DVC');
      Exit;
    end;
    pasoAnterior:=PasoPresetVehiculo;
    case PasoPresetVehiculo of
      pvEsperaEspecial:
        if EspPaso=0 then begin
          if EspResultado=1 then
            PasoPresetVehiculo:=pvEsperaDisponible
          else begin
            AgregaLog('No se aplico flujo vehiculo Pos: '+IntToStr(xpos)+'; se restaura flujo original');
            PasoPresetVehiculo:=pvRestaura;
          end;
        end;
      pvEsperaDisponible:
        if (estatus in [1,5]) and (not SwDesHabilitado) then begin
          IntentosPresetVehiculo:=0;
          PasoPresetVehiculo:=pvAutorizaVenta;
        end;
      pvCancelacion:
        if estatus=1 then
          PasoPresetVehiculo:=pvRestaura
        else if (estatus in [2,9]) and (SecondsBetween(Now,HoraCmndVehiculo)>=SegReintentoEsp) then begin
          EncolaComando('E'+IntToClaveNum(xpos,2));
          SwParado:=true;
          HoraCmndVehiculo:=Now;
        end;
      pvVenta:
        if (estatus=1) and (not swcargando) then begin
          AgregaLog('Restauracion de flujo pendiente Pos: '+IntToStr(xpos));
          PasoPresetVehiculo:=pvRestaura;
        end;
      pvEsperaRestauracion:
        if EspPaso=0 then begin
          if EspResultado=1 then begin
            AgregaLog('Flujo original restaurado Pos: '+IntToStr(xpos)+
              ' Valor: '+FormatFloat('0.00',ValorFlujoOriginal));
            swflujovehiculo:=false;
            PasoPresetVehiculo:=pvLibre;
          end
          else begin
            AgregaLog('Error flujo vehiculo Pos: '+IntToStr(xpos)+
              ': no se restauro el flujo original, requiere DVC');
            PasoPresetVehiculo:=pvError;
          end;
        end;
    end;
    // Pasos que envian comando con el estatus ya evaluado en este ciclo
    case PasoPresetVehiculo of
      pvAutorizaVenta:
        if estatus in [2,8,9] then begin
          AgregaLog('Preset real flujo vehiculo autorizado Pos: '+IntToStr(xpos));
          PasoPresetVehiculo:=pvVenta;
        end
        else if (estatus in [1,5]) and
                ((IntentosPresetVehiculo=0) or (SecondsBetween(Now,HoraCmndVehiculo)>=SegReintentoEsp)) then begin
          if IntentosPresetVehiculo>=MaxIntentosEsp then begin
            AgregaLog('No se autorizo preset real flujo vehiculo Pos: '+IntToStr(xpos)+
              '; se restaura flujo original');
            PasoPresetVehiculo:=pvRestaura;
          end
          else begin
            inc(IntentosPresetVehiculo);
            HoraCmndVehiculo:=Now;
            AgregaLog('Preset real flujo vehiculo Pos: '+IntToStr(xpos)+
              ' Pesos: '+FormatFloat('0.00',PesosPresetVehiculo)+
              ' Litros: '+FormatFloat('0.00',LitrosPresetVehiculo));
            if PesosPresetVehiculo>0 then
              importe_aros:=PesosPresetVehiculo;
            EncolaComando(ArmaPreset(xpos,PesosPresetVehiculo,LitrosPresetVehiculo,CombPresetVehiculo));
          end;
        end;
    end;
    if (PasoPresetVehiculo=pvRestaura) and (estatus=1) and (EspPaso=0) then begin
      IniciaEspecial(xpos,ValorFlujoOriginal);
      PasoPresetVehiculo:=pvEsperaRestauracion;
    end;
    if PasoPresetVehiculo<>pasoAnterior then
      HoraPresetVehiculo:=Now;
  end;
end;

procedure TSQLWReader.ProcesaFluAct(xpos: integer);
var
  xmang:integer;
begin
  with TPosCarga[xpos] do begin
    if not FluAct then
      Exit;
    // Resultado de la manguera en proceso
    if FluActMang<>0 then begin
      if EspPaso<>0 then
        Exit;
      if EspResultado=1 then begin
        AgregaLog('FLUACT aplicado Pos: '+IntToStr(xpos)+' Manguera: '+IntToStr(FluActMang));
        // Si otro FLUACT cambio el porcentaje durante el envio, la manguera queda pendiente
        if Round(EspValor*100)=80000+xpos*100+FluActMang*10+TAdicf[xpos,FluActMang] then
          FluActPendiente[FluActMang]:=false;
        FluActIntentos:=0;
      end
      else begin
        inc(FluActIntentos);
        if FluActIntentos>=MaxIntentosEsp then begin
          AgregaLog('Error FLUACT Pos: '+IntToStr(xpos)+' Manguera: '+IntToStr(FluActMang)+
            ': se descarta despues de '+IntToStr(FluActIntentos)+' intentos');
          FluActPendiente[FluActMang]:=false;
          FluActIntentos:=0;
        end;
      end;
      FluActMang:=0;
      Exit;
    end;
    if (StFlu<>0) or (StProtec<>0) or (estatus<>1) or SwDesHabilitado or SwOCC or (EspPaso<>0) or
       (PasoPresetVehiculo<>pvLibre) then
      Exit;
    xmang:=1;
    while (xmang<=3) and (not FluActPendiente[xmang]) do
      inc(xmang);
    if xmang>3 then begin
      FluAct:=false;
      Exit;
    end;
    FluActMang:=xmang;
    IniciaEspecial(xpos,(80000+xpos*100+xmang*10+TAdicf[xpos,xmang])/100);
  end;
end;

procedure TSQLWReader.ProcesaFluStd;
var
  xpos:integer;
  nombre:string;
begin
  if StFlu in [1,11] then begin
    // Se envia a la primera posicion inactiva sin otro proceso
    for xpos:=1 to MaxPosCarga do
      with TPosCarga[xpos] do
        if (NoComb>0) and (estatus=1) and (not SwDesHabilitado) and (not SwOCC) and
           (EspPaso=0) and (PasoPresetVehiculo=pvLibre) and (FluActMang=0) then begin
          if StFlu=1 then
            IniciaEspecial(xpos,ValorOn/100)
          else
            IniciaEspecial(xpos,ValorOff/100);
          PosFlu:=xpos;
          inc(StFlu);
          Exit;
        end;
  end
  else if (StFlu in [2,12]) and (TPosCarga[PosFlu].EspPaso=0) then begin
    if StFlu=2 then
      nombre:='flustd'
    else
      nombre:='flumin';
    if TPosCarga[PosFlu].EspResultado=1 then begin
      AgregaLog('Envio correcto preset '+nombre+' Pos: '+IntToStr(PosFlu));
      StFlu:=0;
    end
    else begin
      inc(IntentosFlu);
      if IntentosFlu>=MaxIntentosEsp then begin
        AgregaLog('Error preset '+nombre+': se descarta despues de '+IntToStr(IntentosFlu)+' intentos');
        StFlu:=0;
      end
      else
        dec(StFlu);
    end;
    PosFlu:=0;
  end;
end;

// Avanza en cada estatus recibido los presets especiales, el flujo por vehiculo,
// FLUACT y FLUSTD/FLUMIN sin detener el ciclo de consulta
procedure TSQLWReader.ProcesaFlujos;
var
  xpos:integer;
begin
  for xpos:=1 to MaxPosCarga do
    with TPosCarga[xpos] do
      if NoComb>0 then begin
        if EspCancela then begin
          EspCancela:=false;
          if estatus in [2,9] then begin
            AgregaLog('Cancela preset especial interrumpido Posicion '+IntToClaveNum(xpos,2));
            EncolaComando('E'+IntToClaveNum(xpos,2));
            SwParado:=true;
          end;
        end;
        if EspPaso<>0 then
          ProcesaEspecial(xpos);
        ProcesaPresetVehiculo(xpos);
        ProcesaFluAct(xpos);
      end;
  // Protecciones antes que FLUSTD/FLUMIN para leer su resultado antes de que la posicion se reutilice
  ProcesaProtecciones;
  ProcesaFluStd;
end;

// Convierte los litros permitidos (1, 10 y 20) al codigo de bits de las protecciones
function TSQLWReader.CodigoProtecciones(const valores: string): integer;
var
  i:integer;
  valor:string;
begin
  Result:=0;
  for i:=1 to NoElemStrSep(valores,';') do begin
    valor:=Trim(ExtraeElemStrSep(valores,i,';'));
    if valor='' then
      Continue;
    case StrToIntDef(valor,-1) of
      1: Result:=Result or 1;
      10: Result:=Result or 2;
      20: Result:=Result or 4;
    else
      AgregaLog('Proteccion ignorada por no estar permitida: '+valor+' litros');
    end;
  end;
end;

// Envia el preset de protecciones a una posicion inactiva cuando no hay FLUSTD/FLUMIN en curso
procedure TSQLWReader.ProcesaProtecciones;
var
  xpos:integer;
begin
  if (StProtec=1) and (StFlu=0) then begin
    for xpos:=1 to MaxPosCarga do
      with TPosCarga[xpos] do
        if (NoComb>0) and (estatus=1) and (not SwDesHabilitado) and (not SwOCC) and
           (EspPaso=0) and (PasoPresetVehiculo=pvLibre) and (FluActMang=0) then begin
          AgregaLog('Preset protecciones Posicion '+IntToClaveNum(xpos,2)+
            ' Codigo '+IntToStr(ProteccionesWayne));
          IniciaEspecial(xpos,(ValorProteccion+ProteccionesWayne)/100);
          PosProtec:=xpos;
          StProtec:=2;
          Exit;
        end;
  end
  else if (StProtec=2) and (TPosCarga[PosProtec].EspPaso=0) then begin
    if TPosCarga[PosProtec].EspResultado=1 then begin
      AgregaLog('Envio correcto preset protecciones Pos: '+IntToStr(PosProtec)+
        ' Codigo '+IntToStr(ProteccionesWayne));
      StProtec:=0;
    end
    else begin
      inc(IntentosProtec);
      if IntentosProtec>=MaxIntentosEsp then begin
        AgregaLog('Error preset protecciones: se descarta despues de '+IntToStr(IntentosProtec)+' intentos');
        StProtec:=0;
      end
      else
        StProtec:=1;
    end;
    PosProtec:=0;
  end;
end;

end.
