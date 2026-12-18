unit UIGASPAM;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, SvcMgr, Dialogs,
  ExtCtrls, OoMisc, AdPort, ScktComp, IniFiles, ULIBGRAL, DB, RxMemDS, uLkJSON,
  Variants, CRCs, IdHashMessageDigest, IdHash, ActiveX, ComObj, ULIBLICENCIAS;

const
      MCxP=4;  

type
  TSQLPReader = class(TService)
    pSerial: TApdComPort;
    Timer1: TTimer;
    Timer2: TTimer;
    ClientSocket1: TClientSocket;
    procedure ServiceExecute(Sender: TService);
    procedure pSerialTriggerAvail(CP: TObject; Count: Word);
    procedure Timer1Timer(Sender: TObject);
    procedure Timer2Timer(Sender: TObject);
    procedure ClientSocket1Connect(Sender: TObject; Socket: TCustomWinSocket);
    procedure ClientSocket1Disconnect(Sender: TObject; Socket: TCustomWinSocket);
    procedure ClientSocket1Error(Sender: TObject; Socket: TCustomWinSocket;
      ErrorEvent: TErrorEvent; var ErrorCode: Integer);
    procedure ClientSocket1Read(Sender: TObject; Socket: TCustomWinSocket);
  private
    { Private declarations }
    UltimoFlujo: string;         // ultimo FLUSTD o FLUACT aplicado
    HoraUltimoFlujo: TDateTime;
    xPosStop,
    xPosStop2,
    PosTarjeta2,
    ContadorAlarma:integer;
    LineaBuff,
    LineaTimer,
    Linea:string;
    SwEspera,
    SwBcc,
    swcierrabd,
    FinLinea:boolean;
    UltimoStatus:string;
    MapCombs:string;
    LigaCombs:string;
    SnPosCarga:integer;
    SnImporte,SnLitros:real;
    SwError,SwMapOff  :boolean;
    ContEspera1,
    ContEsperaPaso2,
    ContEsperaPaso3,
    ContEsperaPaso4,
    ContEsperaPaso5,
    NumPaso,
    ModoAutorizaPam,
    PrecioCombActual,
    PosicionDispenActual,
    PosicionCargaActual:integer;
    xPosT:Integer;
    ReautorizaPam,
    TipoClb,
    ValorPam1,
    ValorPam2,
    ValorPam3,
    ValorPamf,    
    VersionPam1000,SetUpPAM1000:string;
    ValidaMang:Boolean;
    AjustePAM:Boolean;
    ConfAdic:String;
    FluMinCero:Boolean;
    ComandosFijos:Boolean;
    TAdic31   :array[1..32] of real;
    TAdic32   :array[1..32] of real;
    TAdic33   :array[1..32] of real;    
    conectado, respJson:Boolean;
    rootJSON : TlkJSONbase;
    horaAct:TDateTime; // ultima actividad recibida del bridge
  public
    ListaLog:TStringList;
    ListaLogPetRes:TStringList;
    rutaLog:string;
    confPos:string;
    licencia:string;
    GSentinelKey:string;
    detenido:Boolean;
    estado:Integer;
    digiVol,digiPrec,digiImp:Integer;
  // CONTROL TRAFICO COMANDOS
    ListaCmnd    :TStrings;
    LinCmnd      :string;
    CharCmnd     :char;
    SwEsperaRsp  :boolean;
    ContEsperaRsp:integer;
    FolioCmnd   :integer;
    ContadorTotPos,
    ContadorTot :Integer;
    ListaComandos:TStringList;
    horaLog:TDateTime;
    minutosLog:Integer;
    function GetServiceController: TServiceController; override;
    procedure AgregaLog(lin:string);
    procedure AgregaLogPetRes(lin: string);
    procedure Responder(resp:string);
    procedure ReconectaBridge;
    function FechaHoraExtToStr(FechaHora:TDateTime):String;
    function IniciaPSerial(datosPuerto:string): string;
    procedure ComandoConsola(ss:string);
    procedure ComandoConsolaBuff(ss:string);
    function CalculaBCC(ss:string):char;
    function CRC16(Data: string): string;
    function XorChar(c1,c2:char):char;
    procedure ProcesaLinea;
    procedure EnviaPreset(var rsp:string;xcomb:integer);
    procedure EnviaPreset3(var rsp:string;xcomb:integer);
    function CombustibleEnPosicion(xpos,xposcarga:integer):integer;
    function MangueraEnPosicion(xpos,xposcarga:integer):integer;
    function ValidaCifra(xvalor:real;xenteros,xdecimales:byte):string;
    function PosicionDeCombustible(xpos,xcomb:integer):integer;
    function AgregaPosCarga(posiciones: TlkJSONbase): string;
    function IniciaPrecios(msj: string): string;
    function AutorizarVenta(msj: string): string;
    function DetenerVenta(msj: string): string;
    function ReanudarVenta(msj: string): string;
    function ActivaModoPrepago(msj:string): string;
    function DesactivaModoPrepago(msj:string): string;
    function EjecutaComando(xCmnd:string):integer;
    function FinVenta(msj: string): string;
    function TransaccionPosCarga(msj: string): string;
    function EstadoPosiciones(msj: string): string;
    function TotalesBomba(msj: string): string;
    function Detener: string;
    function Iniciar: string;
    function Shutdown: string;
    function ObtenerEstado: string;
    function GuardarLog:string;
    procedure RegistraUltimoFlujo(const comando, respuesta: string);
    function GuardarLogPetRes:string;
    function RespuestaComando(msj: string): string;
    function ObtenerLog(r: Integer): string;
    function ObtenerLogPetRes(r: Integer): string;
    function ResultadoComando(xFolio:integer):string;
    function Bloquear(msj: string): string;
    function Desbloquear(msj: string): string;
    function Inicializar(msj: string): string;
    procedure LiberaInicializacion;
    function Terminar: string;
    function NoElemStrEnter(xstr:string):word;
    function ExtraeElemStrEnter(xstr:string;ind:word):string;
    function Login(mensaje: string): string;
    function Logout: string;
    function MD5(const usuario: string): string;
    function FluStd(msj: string):string;
    function FluMin:string;
    function FluAct(msj: string):string;
    function FluActOcupado: boolean;
    procedure ActivaFluActTodas;
    procedure GuardaLogComandos;
    procedure ActualizaCampoJSON(xpos:Integer; campo:string; valor:Variant);
    procedure AddPeticionJSON(const aFolio: Integer; const aResultado : string);
    procedure SetEstadoJSON(const AEstado: Integer);
    procedure ApplyTotalLitrosToJSON(const xpos: Integer; const TotalLitros: array of Real);
    { Public declarations }
  end;

type
     tiposcarga = record
       estatus  :integer;
       descestat:string[20];
       importe,
       importeant,
       volumen,
       precio   :real;
       //Isla,
       PosActual:integer; // Posicion del combustible en proceso: 1..NoComb
       estatusant:integer;
       NoComb   :integer; // Cuantos combustibles hay en la posicion
       TComb    :array[1..MCxP] of integer; // Claves de los combustibles
       TCombx    :array[1..MCxP] of integer;
       TPosx      :array[1..MCxP] of integer;
       TDiga    :array[1..MCxP] of integer;
       TDigvol    :array[1..MCxP] of integer;
       //TDigit    :integer;
       TMapa    :array[1..MCxP] of string[6];
       SwMapea    :array[1..MCxP] of boolean;
       //TotalLitrosAnt:array[1..MCxP] of real;
       TotalLitros:array[1..MCxP] of real;
       SwTotales:array[1..MCxP] of boolean;
       TMang    :array[1..MCxP] of integer;
       SwDesp,swprec:boolean;
       SwA:boolean;
       Hora:TDateTime;
       SwInicio:boolean;
       SwInicio2:boolean;
       SwPreset:boolean;
       MontoPreset:string;
       ImportePreset:real;
       Mensaje:string[30];
       swnivelprec,
       swautorizada,
       swautorizando,
       swcargando:boolean;
       swAvanzoVenta:boolean;
       SwActivo,
       SwOCC,SwCmndB,
       SwPidiendoTotales,
       SwDesHabilitado:boolean;
       ModoOpera:string[8];
       TipoPago:integer;
       ContOcc,
       FinVenta:integer;
       HoraOcc:TDateTime;
       CmndOcc:string[25];
       CombActual:Integer;
       MangActual:Integer;
       MangAnterior:Integer;
       FluAct:Boolean;
       FluStd:Boolean;
       FluMin:Boolean;
       swflujovehiculo:boolean;
       flujovehiculo  :integer;
       esDiesel:Boolean;
       HoraPresetFlu:TDateTime;
       HoraReaplicaFluAct:TDateTime; // proxima reaplicacion de FLUACT (0 = sin programar)
       FluActMang:Integer;           // ultima manguera de FLUACT enviada (0 = ninguna)
       HoraPresetFluAct:TDateTime;   // preset de flujo pendiente de cancelar (0 = ninguno, -1 = cancelado, esperando que deje el 9)
       HoraTotales:TDateTime;
       SwTotalesLeidos:boolean; // totales en memoria sin despacho posterior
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
      MaximoDePosiciones = 32;
      NivelPrecioContado='1';
      NivelPrecioCredito='2';
      MaxEsperaRsp=5;
      MaxEspera2=20;
      MaxEspera3=10;

type TMetodos = (NOTHING_e, INITIALIZE_e, PARAMETERS_e, LOGIN_e, LOGOUT_e,
             PRICES_e, AUTHORIZE_e, STOP_e, START_e, SELFSERVICE_e, FULLSERVICE_e,
             BLOCK_e, UNBLOCK_e, PAYMENT_e, TRANSACTION_e, STATUS_e, TOTALS_e, HALT_e,
             RUN_e, SHUTDOWN_e, TERMINATE_e, STATE_e, TRACE_e, SAVELOGREQ_e, RESPCMND_e,
             LOG_e, LOGREQ_e, EJECCMND_e, FLUSTD_e, FLUMIN_e, FLUACT_e);


var
  SQLPReader: TSQLPReader;
  TPosCarga:array[1..32] of tiposcarga;
  TabCmnd  :array[1..200] of RegCmnd;
  LPrecios :array[1..4] of Double;
  MaxPosCarga:integer;
  MaxPosCargaActiva:integer;
  ContDA     :integer;
  SwAplicaCmnd,
  PreciosInicio,
  SwCerrar    :boolean;
  // CONTROL TRAFICO COMANDOS
  ListaCmnd     :TStrings;
  LinCmnd       :string;
  CharCmnd      :char;
  SwEsperaRsp,
  SwEspMin,
  SwComandoB    :boolean;
  FlujoPorVehiculo:Boolean;
  FluMin5:Boolean;
  LinEstadoGen  :string;
  Token        :string;
  Licencia3Ok  :Boolean;
  TAdicf        :array[1..32,1..3] of integer;
  tagx:array[1..3] of integer;
  Txp           :array[1..32] of integer;

implementation

uses StrUtils, TypInfo, DateUtils, Math, UVersionModulo;

{$R *.DFM}

procedure ServiceController(CtrlCode: DWord); stdcall;
begin
  SQLPReader.Controller(CtrlCode);
end;

function TSQLPReader.GetServiceController: TServiceController;
begin
  Result := ServiceController;
end;

procedure TSQLPReader.ServiceExecute(Sender: TService);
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
    ClientSocket1.Host:=ExtraeElemStrSep(config.ReadString('CONF','ServidorSocket','127.0.0.1:1004'), 1, ':');
    ClientSocket1.Port:=StrToInt(ExtraeElemStrSep(config.ReadString('CONF','ServidorSocket','127.0.0.1:1004'), 2, ':'));
    licencia:=config.ReadString('CONF','Licencia','');
    GSentinelKey:=licencia;
    minutosLog:=StrToInt(config.ReadString('CONF','MinutosLog','0'));
    ListaCmnd:=TStringList.Create;
    ListaLog:=TStringList.Create;
    ListaLogPetRes:=TStringList.Create;
    Randomize;
    detenido:=True;
    estado:=-1;
    SwComandoB:=false;
    horaLog:=Now;

    ReautorizaPam:='No';
    FlujoPorVehiculo:=Mayusculas(config.ReadString('CONF','FlujoPorVehiculo',''))='SI';
    SwMapOff:=Mayusculas(config.ReadString('CONF','MapOff','SI'))='SI';
    MapCombs:=config.ReadString('CONF','MapeoCombustibles','');
    LigaCombs:=config.ReadString('CONF','LigueCombustibles','');    
    TipoClb:=config.ReadString('CONF','TipoClb','0');
    ConfAdic:=config.ReadString('CONF','ConfAdic','');
    FluMinCero:=Mayusculas(config.ReadString('CONF','FluMinCero',''))='SI';
    FluMin5:=False;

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

    // Con rootJSON creado Timer2 empieza a conectarse al bridge; el Estado -1 le indica a OpenGas que debe inicializar
    rootJSON:=TlkJSONObject.Create;
    SetEstadoJSON(estado);
    respJson:=True;

    while not Terminated do
      ServiceThread.ProcessRequests(True);
    conectado:=False;
    ClientSocket1.Socket.Close;
  except
    on e:exception do begin
      ListaLog.Add('Error al iniciar servicio: '+e.Message);
      ListaLog.SaveToFile(rutaLog+'\LogDispPetRes'+FiltraStrNum(FechaHoraToStr(Now))+'.txt');
    end;
  end;
end;

procedure TSQLPReader.Timer2Timer(Sender: TObject);
begin
  if (rootJSON = nil) or Terminated then
    Exit;
  try
    try
      Timer2.Enabled:=False;
      if not conectado then begin
        // Sin conexion horaAct marca el ultimo intento; se reintenta cada 3 segundos
        if SecondsBetween(Now,horaAct)<3 then
          Exit;
        horaAct:=Now;
        // Socket.Close libera el intento anterior aunque no haya llegado a conectarse
        try
          ClientSocket1.Socket.Close;
        except
        end;
        ClientSocket1.Active:=True;
        Exit;
      end;

      if SecondsBetween(Now,horaAct)>=5 then begin
        ReconectaBridge;
        Exit;
      end;

      if not respJson then
        Responder('PING')
      else
        Responder(TlkJSON.GenerateText(rootJSON));

      if (estado>0) and (pSerial.Open) then
        Timer1.Enabled:=True;
    except
      on e:Exception do begin
        AgregaLog('Error Timer2Timer: '+e.Message);
        GuardarLog;
      end;
    end;
  finally
    Timer2.Enabled := (not conectado) or (estado<=0) or (not pSerial.Open);
  end;
end;

procedure TSQLPReader.ClientSocket1Connect(Sender: TObject;
  Socket: TCustomWinSocket);
begin
  conectado:=True;
  horaAct:=Now;
  AgregaLog('Conectado al bridge '+ClientSocket1.Host+':'+IntToStr(ClientSocket1.Port));
end;

procedure TSQLPReader.ClientSocket1Disconnect(Sender: TObject;
  Socket: TCustomWinSocket);
begin
  if conectado then
    ReconectaBridge;
end;

procedure TSQLPReader.ClientSocket1Error(Sender: TObject;
  Socket: TCustomWinSocket; ErrorEvent: TErrorEvent;
  var ErrorCode: Integer);
begin
  if conectado then
    AgregaLog('Error de socket con el bridge: '+IntToStr(ErrorCode));
  ErrorCode:=0;
  conectado:=False;
  Timer2.Enabled:=True;
end;

// Marca la conexion como perdida; Timer2 la restablece. El poleo del dispensario sigue activo
procedure TSQLPReader.ReconectaBridge;
begin
  AgregaLog('Se perdio la comunicacion con el bridge, se reconecta');
  conectado:=False;
  Timer2.Enabled:=True;
end;

procedure TSQLPReader.ClientSocket1Read(Sender: TObject;
  Socket: TCustomWinSocket);
  var
    mensaje,comando,parametro:string;
    i,folio:Integer;
    metodoEnum:TMetodos;
begin
  folio:=0;
  try
    horaAct:=Now;
    mensaje:=Socket.ReceiveText;
    if mensaje='' then
      Exit;
    AgregaLogPetRes('R '+mensaje);

    // Formato: folio|DISPENSERS|comando|parametros (o DISPENSERSX)
    folio:=StrToIntDef(ExtraeElemStrSep(mensaje,1,'|'),0);
    comando:=UpperCase(ExtraeElemStrSep(mensaje,3,'|'));

    if (Length(comando)=1) and (StrToIntDef(comando,-99) in [0,1]) then begin
      if comando='1' then begin
        if not pSerial.Open then
          pSerial.Open:=True;
        NumPaso:=0;
        SwEsperaRsp:=False;
        ContEspera1:=0;
        LineaBuff:='';
        // Timer2 solo se apaga cuando Timer1 toma el envio del JSON
        if estado>0 then begin
          Timer1.Enabled:=True;
          Timer2.Enabled:=False;
        end;
        AddPeticionJSON(folio,'1');
        Responder(TlkJSON.GenerateText(rootJSON));
      end
      else begin
        if pSerial.Open then
          pSerial.Open:=False;
        Timer1.Enabled:=False;
        AddPeticionJSON(folio,'1');
        Responder(TlkJSON.GenerateText(rootJSON));
        respJson:=False;
        Timer2.Enabled:=True;
      end;
      Exit;
    end;

    if NoElemStrSep(mensaje,'|')>3 then begin
      for i:=4 to NoElemStrSep(mensaje,'|') do
        parametro:=parametro+ExtraeElemStrSep(mensaje,i,'|')+'|';

      if parametro[Length(parametro)]='|' then
        Delete(parametro,Length(parametro),1);
    end;

    metodoEnum := TMetodos(GetEnumValue(TypeInfo(TMetodos), comando+'_e'));

    case metodoEnum of
      NOTHING_e:
        AddPeticionJSON(folio, 'True|');
      INITIALIZE_e:
        AddPeticionJSON(folio, Inicializar(parametro));
      PARAMETERS_e:
        AddPeticionJSON(folio, 'True|');
      LOGIN_e:
        AddPeticionJSON(folio, Login(parametro));
      LOGOUT_e:
        AddPeticionJSON(folio, Logout);
      PRICES_e:
        AddPeticionJSON(folio, IniciaPrecios(parametro));
      AUTHORIZE_e:
        AddPeticionJSON(folio, AutorizarVenta(parametro));
      STOP_e:
        AddPeticionJSON(folio, DetenerVenta(parametro));
      START_e:
        AddPeticionJSON(folio, ReanudarVenta(parametro));
      SELFSERVICE_e:
        AddPeticionJSON(folio, ActivaModoPrepago(parametro));
      FULLSERVICE_e:
        AddPeticionJSON(folio, DesactivaModoPrepago(parametro));
      BLOCK_e:
        AddPeticionJSON(folio, Bloquear(parametro));
      UNBLOCK_e:
        AddPeticionJSON(folio, Desbloquear(parametro));
      PAYMENT_e:
        AddPeticionJSON(folio, FinVenta(parametro));
      TRANSACTION_e:
        AddPeticionJSON(folio, TransaccionPosCarga(parametro));
      STATUS_e:
        AddPeticionJSON(folio, EstadoPosiciones(parametro));
      TOTALS_e:
        AddPeticionJSON(folio, TotalesBomba(parametro));
      HALT_e:
        AddPeticionJSON(folio, Detener);
      RUN_e:
        AddPeticionJSON(folio, Iniciar);
      SHUTDOWN_e:
        AddPeticionJSON(folio, Shutdown);
      TERMINATE_e:
        AddPeticionJSON(folio, Terminar);
      STATE_e:
        AddPeticionJSON(folio, ObtenerEstado);
      TRACE_e:
        AddPeticionJSON(folio, GuardarLog);
      SAVELOGREQ_e:
        AddPeticionJSON(folio, GuardarLogPetRes);
      RESPCMND_e:
        AddPeticionJSON(folio, RespuestaComando(parametro));
      LOG_e:
        AddPeticionJSON(folio, ObtenerLog(StrToIntDef(parametro, 0)));
      LOGREQ_e:
        AddPeticionJSON(folio, ObtenerLogPetRes(StrToIntDef(parametro, 0)));
      EJECCMND_e:
        AddPeticionJSON(folio, 'True|'+IntToStr(EjecutaComando(parametro))+'|');
      FLUSTD_e:
        AddPeticionJSON(folio, FluStd(parametro));
      FLUMIN_e:
        AddPeticionJSON(folio, FluMin);
      FLUACT_e:
        AddPeticionJSON(folio, FluAct(parametro));
    else
      AddPeticionJSON(folio, 'False|Comando desconocido|');
    end;
  except
    on e:Exception do begin
      AgregaLogPetRes('Error ClientSocket1Read: '+e.Message);
      GuardarLogPetRes;
      AddPeticionJSON(folio, 'False|'+e.Message+'|');
    end;
  end;
end;

procedure TSQLPReader.AgregaLog(lin: string);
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

procedure TSQLPReader.AgregaLogPetRes(lin: string);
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

procedure TSQLPReader.Responder(resp: string);
begin
  try
    ClientSocket1.Socket.SendText(resp);
    AgregaLogPetRes('E '+resp);
  except
    on e:Exception do begin
      AgregaLogPetRes('Error Responder: '+e.Message);
      ReconectaBridge;
    end;
  end;
end;

procedure TSQLPReader.ActualizaCampoJSON(xpos: Integer;
  campo: string; valor: Variant);
var
  posArr : TlkJSONlist;
  posObj : TlkJSONObject;
  field  : TlkJSONbase;
  i      : Integer;
begin
  try
    posArr := TlkJSONlist(rootJSON.Field['PosCarga']);
    if posArr = nil then
      Exit;

    for i := 0 to posArr.Count - 1 do begin
      posObj := TlkJSONObject(posArr.Child[i]);
      if (posObj <> nil) and (posObj.Field['DispenserId'] <> nil) and (posObj.Field['DispenserId'].Value = xpos) then begin
        field := posObj.Field[campo];
        if field <> nil then
          field.Value := valor;
        Exit;
      end;
    end;
  except
    on e:Exception do
      AgregaLog('Error ActualizaCampoJSON: '+e.Message);
  end;
end;

procedure TSQLPReader.SetEstadoJSON(const AEstado: Integer);
var
  estadoNode: TlkJSONbase;
begin
  estadoNode := rootJSON.Field['Estado'];

  if Assigned(estadoNode) then
    estadoNode.Value := AEstado
  else
    TlkJSONObject(rootJSON).Add('Estado', TlkJSONnumber.Generate(AEstado));
end;

procedure TSQLPReader.AddPeticionJSON(const aFolio: Integer;
  const aResultado: string);
var
  petArr : TlkJSONlist;
  petObj : TlkJSONObject;
begin
  try
    // Folio 0: NOTHING del bridge, no se reporta
    if aFolio <= 0 then
      Exit;

    petArr := TlkJSONlist(rootJSON.Field['Peticiones']);
    if petArr = nil then begin
      petArr := TlkJSONlist.Create;
      TlkJSONobject(rootJSON).Add('Peticiones', petArr);
    end;

    while petArr.Count >= 2 do
      petArr.Delete(0);

    petObj := TlkJSONObject.Create;
    petObj.Add('Folio',     aFolio);
    petObj.Add('Resultado', aResultado);

    petArr.Add(petObj);
    respJson:=True;
  except
    on e:Exception do
      AgregaLog('Error AddPeticionJSON: '+e.Message);
  end;
end;

procedure TSQLPReader.ApplyTotalLitrosToJSON(const xpos: Integer;
  const TotalLitros: array of Real);
var
  posArr    : TlkJSONlist;
  hosesArr  : TlkJSONlist;
  posObj    : TlkJSONObject;
  totalNode : TlkJSONbase;
  i, j      : Integer;
begin
  try
    posArr := TlkJSONlist(rootJSON.Field['PosCarga']);
    if posArr = nil then
      Exit;

    for i := 0 to posArr.Count - 1 do begin
      posObj := TlkJSONObject(posArr.Child[i]);
      if (posObj <> nil) and (posObj.Field['DispenserId'] <> nil) and (posObj.Field['DispenserId'].Value = xpos) then begin
        hosesArr := TlkJSONlist(posObj.Field['Hoses']);
        if hosesArr <> nil then
          for j := 0 to hosesArr.Count - 1 do begin
            if j > High(TotalLitros) then
              Break;
            totalNode := hosesArr.Child[j].Field['Total'];
            if totalNode <> nil then
              totalNode.Value := TotalLitros[j];
          end;
        Exit;
      end;
    end;
  except
    on e:Exception do
      AgregaLog('Error ApplyTotalLitrosToJSON: '+e.Message);
  end;
end;

function TSQLPReader.FechaHoraExtToStr(FechaHora: TDateTime): String;
begin
  result:=FechaPaq(FechaHora)+' '+FormatDatetime('hh:mm:ss.zzz',FechaHora);
end;

function TSQLPReader.IniciaPSerial(datosPuerto: string): string;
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

procedure TSQLPReader.ComandoConsola(ss: string);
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
    if not ComandosFijos then
      Timer1.Enabled:=true;
  end;
end;

function TSQLPReader.CalculaBCC(ss: string): char;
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

function TSQLPReader.XorChar(c1, c2: char): char;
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

procedure TSQLPReader.pSerialTriggerAvail(CP: TObject; Count: Word);
var I:Word;
    C:Char;
begin
  ContadorAlarma:=0;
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
    if (C=idACK)or(c=idNAK) then
      FinLinea:=true;
  end;
  if FinLinea then begin
    LineaTimer:=Linea;
    AgregaLog('R '+LineaTimer);
    Linea:='';
    SwBcc:=false;
    FinLinea:=false;
    SwError:=(lineaTimer=idNak);
    if SwError then
      Inc(NumPaso);
    ProcesaLinea;
    LineaTimer:='';
  end;
end;

procedure TSQLPReader.ProcesaLinea;
label uno;
var lin,ss,rsp,ss2,
    xestado,xmodo,precios,xprodauto,flujoStr:string;
    simp,sval,spre:string[20];
    i,xpos,xposx,xcmnd,combx,
    XMANG,XCTE,XVEHI,
    xcomb,xp,xc,xfolio:integer;
    xgrade:char;
    precioComb,xadic,
    ximporte:real;
    xvol,ximp:real;
    swerr,SwAplicaMapa,swAllTotals,SwFlu,SwCerrarMin:boolean;
    SnImporteStr,SnLitrosStr,decImporteStr:String;
begin
  try
    Timer1.Enabled:=False;
    if (minutosLog>0) and (MinutesBetween(Now,horaLog)>=minutosLog) then begin
      horaLog:=Now;
      GuardarLog;
    end;
    if LineaTimer='' then
      exit;
    SwEsperaRsp:=false;
    SwFlu:=True;
    if length(LineaTimer)>3 then begin
      lin:=copy(lineaTimer,2,length(lineatimer)-3);
    end
    else
      lin:=LineaTimer;
    LineaTimer:='';
    if lin='' then
      exit;
    case lin[1] of
     'B':begin // pide estatus de todas las bombas
           try
             SwAplicaMapa:=true;
             ContEspera1:=0;
             ss:=copy(lin,4,length(lin)-3);
             MaxPosCargaActiva:=length(ss);
             xestado:='';
             if MaxPosCargaActiva>MaxPosCarga then
               MaxPosCargaActiva:=MaxPosCarga;
             for xpos:=1 to MaxPosCargaActiva do begin
               with TPosCarga[xpos] do begin
                 SwAutorizando:=false;
                 SwCmndB:=true;
                 if estatusant<>estatus then
                   SwA:=true; //CAMBIO
                 estatusant:=estatus;
                 estatus:=StrToIntDef(ss[xpos],0);
                 if estatus<>1 then
                   SwTotalesLeidos:=False;
                 ActualizaCampoJSON(xpos, 'Estatus', estatus);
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
                 case estatus of
                   0:begin
                       descestat:='---';  // OFFLINE
                       swautorizada:=false;
                     end;
                   1:begin              // IDLE
                       if (estatusant in [9,2]) then begin
                         if (now-TPosCarga[xpos].HoraOcc)<=60*tmsegundo then begin
                           AgregaLog('Reenvia: '+TPosCarga[xpos].CmndOcc);
                           ComandoConsola(TPosCarga[xpos].CmndOcc);
                           esperamiliseg(100);
                           TPosCarga[xpos].HoraOcc:=now-1000*tmsegundo;
                           exit;
                         end;
                       end;
                       if swprec then
                         swprec:=false;
                       swautorizada:=false;
                       descestat:='Inactivo';
                       if SwComandoB then begin
                         if not swnivelprec then begin
                           xPosT:=xpos;
                           ComandoConsola('T'+inttoclavenum(xpos,2)+'1'); // NIVEL DE PRECIOS: CASH
                           swnivelprec:=True;
                           exit;
                           SwAPlicaMapa:=false;
                         end;
                       end;
                       if (estatusant<>estatus) then begin
                         if swflujovehiculo then begin
                          xprodauto:='000000';
                           with TPosCarga[xpos] do begin
                             for xc:=1 to NoComb do if xc in [1..4] then begin
                               xp:=TPosx[xc];
                               if xp in [1..6] then
                                 xprodauto[xp]:='1';
                             end;
                           end;
                           xp:=txp[xpos];
                           if (TipoClb='5') and FluMin5 then
                             ValorPamF:='80'+inttostr(xpos)+inttostr(xp)+'0'
                           else begin
                             ss2:=inttostr(TAdicf[xpos,xp]);
                             ValorPamF:='80'+inttostr(xpos)+inttostr(xp)+ss2[1];
                           end;

                           if VersionPam1000='3' then
                             ListaCmnd.Add('@020'+IntToClaveNum(xpos,2)+'010'+ValorPAMF+xprodauto)
                           else
                             ListaCmnd.Add('P'+IntToClaveNum(xpos,2)+'01000'+ValorPAMF+'0');
                           HoraPresetFluAct:=Now;
                           swflujovehiculo:=false;
                         end;
                         FinVenta:=0;
                         TipoPago:=0;
                         SwOcc:=false;
                         ContOcc:=0;
                       end;
                       // FLUACT se reaplica entre 60 y 63 minutos despues de aplicarse
                       if (TipoClb='5') and (not FluMin5) and (HoraReaplicaFluAct>0) and (Now>=HoraReaplicaFluAct) then begin
                         HoraReaplicaFluAct:=0;
                         AgregaLog('Reaplica FLUACT Pos: '+IntToStr(xpos));
                         RegistraUltimoFlujo('FLUACT','OK');
                         FluAct:=True;
                       end;
                       // FLUACT: un preset por manguera y por vuelta; la cancelacion va en una vuelta posterior
                       if (FluAct) and (SwFlu) and (HoraPresetFluAct=0) then begin
                         xmang:=FluActMang+1;
                         xadic:=0;
                         while xmang<=3 do begin
                           case xmang of
                             1:xadic:=TAdic31[xpos];
                             2:xadic:=TAdic32[xpos];
                             else xadic:=TAdic33[xpos];
                           end;
                           if (xadic>0) or (FluMin) then
                             Break;
                           inc(xmang);
                         end;
                         if xmang<=3 then begin
                           xprodauto:='000000';
                           for xc:=1 to NoComb do if xc in [1..4] then begin
                             xp:=TPosx[xc];
                             if xp in [1..6] then
                               xprodauto[xp]:='1';
                           end;
                           if TipoClb='7' then
                             ss2:='957'+IfThen(esDiesel,'4','3')+FloatToStr(xadic)
                           else
                             ss2:='8'+IntToClaveNum(xpos,2)+IntToStr(xmang)+IfThen((TipoClb='5') and FluMin5,'0',FloatToStr(xadic));
                           if VersionPam1000='3' then
                             ListaCmnd.Add('@020'+IntToClaveNum(xpos,2)+'010'+ss2+xprodauto)
                           else
                             ListaCmnd.Add('P'+IntToClaveNum(xpos,2)+'01000'+ss2+'0');
                           FluActMang:=xmang;
                           HoraPresetFluAct:=Now;
                           FluMin:=False;
                         end
                         else begin
                           FluActMang:=0;
                           FluAct:=False;
                           if TipoClb='5' then begin
                             if not FluMin5 then
                               HoraReaplicaFluAct:=IncSecond(Now,3600+Random(181))
                             else
                               HoraReaplicaFluAct:=0;
                           end;
                         end;
                       end
                       else if (FluStd) and (SwFlu) and (HoraPresetFluAct=0) then begin
                         if VersionPam1000='3' then
                           ListaCmnd.Add('@020'+IntToClaveNum(xpos,2)+'010937150111000')
                         else
                           ListaCmnd.Add('P'+IntToClaveNum(xpos,2)+'0'+'1'+'000937150');
                         HoraPresetFluAct:=Now;
                         FluStd:=False;
                         SwFlu:=False;
                       end
                       else if (FluMin) and (SwFlu) and (HoraPresetFluAct=0) then begin
                         if VersionPam1000='3' then
                           ListaCmnd.Add('@020'+IntToClaveNum(xpos,2)+'010924760111000')
                         else
                           ListaCmnd.Add('P'+IntToClaveNum(xpos,2)+'0'+'1'+'000924760');
                         HoraPresetFluAct:=Now;
                         FluMin:=False;
                         SwFlu:=False;
                       end;
                     end;
                   2:begin              // BUSY
                       descestat:='Despachando';
                       //IniciaCarga:=true;
                       SwCargando:=true;
                       SwPidiendoTotales:=False;
                       SwTotalesLeidos:=False;
                       SwDesp:=False;
                     end;
                   3:begin
                       descestat:='Fin de Venta';       // EOT
                       TPosCarga[xpos].HoraOcc:=now-1000*tmsegundo;
                     end;
                   5:begin
                       descestat:='Pistola Levantada';  // CALL
                       if (estatusant<>estatus) then begin
                         swautorizada:=false;
                         FinVenta:=0;
                         TipoPago:=0;
                         //SwArosMag:=false;
                         SwOcc:=false;
                         ContOcc:=0;
                       end;
                     end;
                   6:begin
                       descestat:='Cerrada';            // CLOSED
                       ComandoConsola('L'+inttoclavenum(xpos,2));
                       EsperaMiliSeg(100);
                     end;
                   8:begin
                       descestat:='Detenida';           // STOP
                     end;
                   9:begin
                       descestat:='Autorizada';         // AUTHORIZED
                       swautorizada:=true;
                       if SecondsBetween(Now,HoraPresetFlu) in [2..10] then begin
                         ListaCmnd.Add('E'+IntToClaveNum(xpos,2)); // STOP
                         HoraPresetFlu:=0;
                         if SwEspMin then begin
                           SwCerrarMin:=True;
                           for xposx:=1 to MaxPosCarga do
                             if (TPosCarga[xposx].FluStd) or (TPosCarga[xposx].FluMin) then
                               SwCerrarMin:=False;
                           if SwCerrarMin then begin
                             GuardarLog;
                           end;
                         end;
                       end;
                     end;
                 end;
                 // Cancela el preset de flujo enviado en una vuelta anterior; -1 = 'E' enviada, espera que deje el 9
                 if (HoraPresetFluAct>0) and (MilliSecondsBetween(Now,HoraPresetFluAct)>=500) then begin
                   ListaCmnd.Add('E'+IntToClaveNum(xpos,2));
                   HoraPresetFluAct:=-1;
                 end
                 else if (HoraPresetFluAct<0) and (estatus<>9) then
                   HoraPresetFluAct:=0;
                 case estatus of
                   0,6:begin
                       xestado:=xestado+'0';
                     end;
                   2:xestado:=xestado+'2';
                   else xestado:=xestado+'1';
                 end;
               end;
             end;

             if not SwComandoB then begin
               SwComandoB:=true;
               if VersionPam1000='3' then begin
                 if SetUpPAM1000='' then
                   ComandoConsola('D06222'); // D05233
                 Esperamiliseg(500);
                 if SetUpPAM1000<>'.' then
                   ComandoConsola('D0'+SetUpPAM1000);
               end
               else if SetUpPAM1000<>'' then
                 ComandoConsola('D0'+SetUpPAM1000);
               EsperaMiliSeg(500);
               exit;
             end;
             if (swcomandob) then begin
               // MAPEA LOS PRODUCTOS
               if SwAplicaMapa then begin
                 for xpos:=1 to MaxPosCargaActiva do with TPosCarga[xpos] do begin
                   for i:=1 to MCxP do if SwMapea[i] then begin
                     if TMapa[i]<>'' then
                       ComandoConsola(TMapa[i]);
                     SwMapea[i]:=false;
                     ContEspera1:=10;
                     exit;
                   end;
                 end;
               end
               else begin
                 ContEspera1:=10;
                 exit;
               end;
               // Checa las posiciones que estan en fin de ventas
               for xpos:=1 to MaxPosCargaActiva do begin
                 with TPosCarga[xpos] do begin
                   case Estatus of
                     6:if SwInicio then begin
                         ss:='L'+IntToClaveNum(xpos,2); // OPEN PUMP
                         ComandoConsola(ss);
                         EsperaMiliSeg(100);
                         SwInicio:=false;
                       end;
                     5:if (not SwDesHabilitado)and(not swautorizada) then begin
                         if (ModoOpera='Normal') then
                           SwInicio:=false;
                       end
                       else if (swautorizada)and(ReautorizaPam='Si') then begin
                         if (now-TPosCarga[xpos].HoraOcc)<=60*tmsegundo then begin
                           AgregaLog('Reenvia: '+TPosCarga[xpos].CmndOcc);
                           ComandoConsola(TPosCarga[xpos].CmndOcc);
                           esperamiliseg(100);
                           TPosCarga[xpos].HoraOcc:=now-1000*tmsegundo;
                           exit;
                         end;
                       end;
                     8:if (ModoOpera='Normal') then begin
                         ss:='G'+IntToClaveNum(xpos,2); // RESTART
                         ComandoConsola(ss);
                         EsperaMiliSeg(100);
                       end;
                   end;
                 end;
               end;
             end;

             // GUARDA VALORES DE DISPENSARIOS CARGANDO
             lin:='';xestado:='';xmodo:='';
             for xpos:=1 to MaxPosCarga do with TPosCarga[xpos] do begin
               ActualizaCampoJSON(xpos, 'Volumen', volumen);
               ActualizaCampoJSON(xpos, 'Precio', precio);
               ActualizaCampoJSON(xpos, 'Importe', importe);
               xmodo:=xmodo+ModoOpera[1];
               if not SwDesHabilitado then begin
                 case estatus of
                   0:xestado:=xestado+'0'; // Sin Comunicacion
                   1:xestado:=xestado+'1'; // Inactivo (Idle)
                   2:xestado:=xestado+'2'; // Cargando (In Use)
                   3:xestado:=xestado+'3'; // Fin de Carga (Used)
                   5:xestado:=xestado+'5'; // Llamando (Calling) Pistola Levantada
                   9:xestado:=xestado+'9'; // Autorizado
                   8:xestado:=xestado+'8'; // Detenido (Stoped)
                   else xestado:=xestado+'0';
                 end;
               end
               else xestado:=xestado+'7'; // Deshabilitado
               ss:=inttoclavenum(xpos,2)+'/'+inttostr(xcomb);
               ss:=ss+'/'+FormatFloat('###0.##',volumen);
               ss:=ss+'/'+FormatFloat('#0.##',precio);
               ss:=ss+'/'+FormatFloat('####0.##',importe);
               lin:=lin+'#'+ss;
               //end;
             end;
             if lin='' then
               lin:=xestado+'#'
             else
               lin:=xestado+lin;
             lin:=lin+'&'+xmodo;
             LinEstadoGen:=xestado;
             // FIN

             NumPaso:=2;
             PosicionCargaActual:=0;
           except
             NumPaso:=2;
             PosicionCargaActual:=0;
           end;
         end;
     'A':begin // RECIBE LECTURA DE BOMBA
           try
             xpos:=StrToIntDef(copy(lin,2,2),0);
             if (xpos in [1..maxposcarga]) then begin
               ContEsperaPaso2:=0;
               with TPosCarga[xpos] do begin
                 Mensaje:='';
                 if lin[4]='0' then begin // POSICION ESTA CARGANDO
                   swinicio2:=false;
                   importeant:=importe;
                   simp:=copy(lin,14,8);
                   if digiImp=1 then
                     importe:=StrToFloat(simp)/100
                   else if digiImp=2 then
                     importe:=StrToFloat(simp)/1000
                   else
                     importe:=StrToFloat(simp)/10000;
                   volumen:=0;
                   precio:=0;
                   CombActual:=0;
                   PosActual:=0;
                   MangActual:=0;
                   MangAnterior:=0;
                   if not swAvanzoVenta then
                     swAvanzoVenta:=importe>0;
                 end
                 else if lin[4]='\' then begin // POSICION NO MAPEADA
                   for i:=1 to nocomb do
                     SwMapea[i]:=true;
                   Mensaje:='No Mapeada';
                 end
                 else begin // VENTA CONCLUIDA
                   xGrade:=lin[4];
                   AgregaLog('xGrade: '+xgrade);
                   PosActual:=0;
                   for i:=1 to MCxP do
                     if xGrade=IntToStr(TComb[i]) then
                       PosActual:=TPosx[i];
                   if (PosActual=0) then begin   // Perdio el mapeo
                     for i:=1 to nocomb do
                       SwMapea[i]:=true;
                   end
                   else begin
                     try
                       swinicio2:=false;
                       if digiVol=1 then
                         volumen:=StrToFloat(copy(lin,6,8))/100
                       else if digiVol=2 then
                         volumen:=StrToFloat(copy(lin,6,8))/1000
                       else if digiVol=3 then
                         volumen:=StrToFloat(copy(lin,6,8))/10000;
                       simp:=copy(lin,14,8);
                       spre:=copy(lin,22,5);

                       if digiPrec=1 then
                         precio:=StrToFloat(spre)/100
                       else if digiPrec=2 then
                         precio:=StrToFloat(spre)/1000
                       else if digiPrec=3 then
                         precio:=StrToFloat(spre)/10000;

                       if digiImp=1 then
                         importe:=StrToFloat(simp)/100
                       else if digiImp=2 then
                         importe:=StrToFloat(simp)/1000
                       else importe:=StrToFloat(simp)/10000;

                       if (2*volumen*precio<importe) then
                         importe:=importe/10;
                       if (2*importe<volumen*precio) then
                         importe:=importe*10;

                       if AjustePAM then begin
                         ximporte:=AjustaFloat(volumen*precio,2);
                         if abs(importe-ximporte)>=0.015 then
                           importe:=ximporte;
                       end;

                       if ValidaMang then begin
                         if (MangAnterior>0) and (MangAnterior=MangueraEnPosicion(xpos,PosActual)) then begin
                           MangActual:=MangueraEnPosicion(xpos,PosActual);
                           xcomb:=CombustibleEnPosicion(xpos,PosActual);
                           CombActual:=CombustibleEnPosicion(xpos,PosActual);
                         end
                         else begin
                           MangAnterior:=MangueraEnPosicion(xpos,PosActual);
                           importe:=0;
                           precio:=0;
                           volumen:=0;
                         end;
                       end
                       else begin
                         MangActual:=MangueraEnPosicion(xpos,PosActual);
                         xcomb:=CombustibleEnPosicion(xpos,PosActual);
                         CombActual:=CombustibleEnPosicion(xpos,PosActual);
                       end;

                       if (not swAvanzoVenta) and (SwCargando) then begin
                         swAvanzoVenta:=(importe<>importeant) and (SwCargando) and (importe>0) and ((importeant>0) or (importe-importeant<IfThen(xcomb=3,80,40)));
                         AgregaLog(ifthen(swAvanzoVenta,'swAvanzoVenta','NOT')+' Estatus='+IntToStr(Estatus)+' ImporteAnt: '+FloatToStr(importeant)+' Importe: '+FloatToStr(importe));
                       end;

                       if estatus<>2 then
                         SwCargando:=false;

                       if (swAvanzoVenta) and (Estatus in [1,3,5,9]) and (MangActual>0) then begin// EOT
                         swAvanzoVenta:=False;
                         swdesp:=true;
                         SwPidiendoTotales:=True;
                         SwTotales[PosActual]:=True;
                       end;

                       importeant:=importe;

                       if LigaCombs<>'' then begin
                         if ExtraeElemStrSep(LigaCombs,1,':')=IntToStr(CombActual) then
                           CombActual:=StrToInt(ExtraeElemStrSep(LigaCombs,2,':'));
                       end;

                       ActualizaCampoJSON(xpos, 'Volumen', volumen);
                       ActualizaCampoJSON(xpos, 'Precio', precio);
                       ActualizaCampoJSON(xpos, 'Importe', importe);
                       ActualizaCampoJSON(xpos, 'Combustible', CombActual);
                       ActualizaCampoJSON(xpos, 'Manguera', MangActual);
                       ActualizaCampoJSON(xpos, 'HoraOcc', FormatDateTime('yyyy-mm-dd',now)+'T'+FormatDateTime('hh:nn',now));

                       if (TPosCarga[xpos].finventa=0) then begin
                         if Estatus=3 then begin // EOTS
                           TPosCarga[xpos].finventa:=0;
  //                         ss:='R'+IntToClaveNum(xpos,2); // VENTA COMPLETA
  //                         ComandoConsola(ss);
  //                         EsperaMiliSeg(100);
                         end;
                       end;
                     except
                     end;
                   end;
                 end;
               end;
             end;
           except
             AgregaLog('ERROR EN COMANDO A');
           end
         end;
     '@':begin // RECIBE TOTAL DE LA POSICION
           try
             xpos:=StrToIntDef(copy(lin,5,2),0);
             if (xpos in [1..maxposcarga]) then begin
               with TPosCarga[xpos] do begin
                 xgrade:=lin[8];
                 for i:=1 to nocomb do if IntToStr(TComb[i])=xgrade then begin
                   SwTotales[i]:=false;
                   TotalLitros[i]:=StrToFloat(copy(lin,9,10))/100;
                 end;
                 if nocomb=1 then begin
                   for i:=1 to 4 do
                     SwTotales[i]:=false;
                 end
                 else if nocomb>=2 then begin
                   xgrade:=lin[37];
                   for i:=1 to nocomb do if IntToStr(TComb[i])=xgrade then begin
                     SwTotales[i]:=false;
                     TotalLitros[i]:=StrToFloat(copy(lin,38,10))/100;
                   end;
                   if nocomb>=3 then begin
                     xgrade:=lin[66];
                     for i:=1 to nocomb do if IntToStr(TComb[i])=xgrade then begin
                       SwTotales[i]:=false;
                       TotalLitros[i]:=StrToFloat(copy(lin,67,10))/100;
                     end;
                     if nocomb=4 then begin
                       xgrade:=lin[95];
                       for i:=1 to nocomb do if IntToStr(TComb[i])=xgrade then begin
                         SwTotales[i]:=false;
                         TotalLitros[i]:=StrToFloat(copy(lin,96,10))/100;
                       end;
                     end;
                   end;
                 end;
                 ApplyTotalLitrosToJSON(xpos,TotalLitros);
                 SwTotalesLeidos:=True;
                 for i:=1 to nocomb do if SwTotales[i] then
                   SwTotalesLeidos:=False;
               end;
             end;
           except
             AgregaLog('ERROR EN COMANDO @');
           end
         end;
     'C':begin // RECIBE TOTAL DE UNA PISTOLA
           try
             xpos:=StrToIntDef(copy(lin,2,2),0);
             if (xpos in [1..maxposcarga]) then begin
               xgrade:=lin[4];
               with TPosCarga[xpos] do begin
                 for i:=1 to nocomb do if IntToStr(TComb[i])=xgrade then begin
                   SwTotales[i]:=false;
                   TotalLitros[i]:=StrToFloat(copy(lin,6,10))/100;
                 end;
                 ApplyTotalLitrosToJSON(xpos,TotalLitros);
                 SwTotalesLeidos:=True;
                 for i:=1 to nocomb do if SwTotales[i] then
                   SwTotalesLeidos:=False;
               end;
             end;
           except
             AgregaLog('ERROR EN COMANDO C');
           end
         end;
   idAck:if NumPaso=1 then begin
           if xPosT in [1..MaxPosCargaActiva] then
             TPosCarga[xPosT].swnivelprec:=true;
         end
         else if NumPaso=5 then
           ContEsperaPaso5:=0;
   idNak:if NumPaso=4 then  // ERROR EN CAMBIO DE PRECIOS
           ContEsperaPaso4:=0
         else if NumPaso=5 then
           ContEsperaPaso5:=0;
    end;

    if (ListaCmnd.Count>0)and(not SwEsperaRsp) then begin
      ss:=ListaCmnd[0];
      ListaCmnd.Delete(0);
      ComandoConsola(ss);
      exit;
    end;

    // checa lecturas de dispensarios
    if NumPaso=2 then begin
      try
        if PosicionCargaActual<MaxPosCargaActiva then begin
          repeat
            Inc(PosicionCargaActual);
            with TPosCarga[PosicionCargaActual] do if NoComb>0 then begin
              if (estatus<>estatusant)or(estatus>1) or (((SwA)or(swinicio2))and(estatus>0)) then begin //CAMBIO
                if (estatus in [1,2,3,8]) then begin
                  SwA:=false;
                  ComandoConsola('A'+IntToClaveNum(PosicionCargaActual,2));
                  exit;
                end;
              end;
            end;
          until (PosicionCargaActual>=MaxPosCargaActiva);
          if not SwEsperaRsp then begin
            NumPaso:=3;
            PosicionCargaActual:=0;
          end;
        end
        else if not SwEsperaRsp then begin
          NumPaso:=3;
          PosicionCargaActual:=0;
        end;
      except
        AgregaLog('ERROR PASO 2');
        NumPaso:=3;
        PosicionCargaActual:=0;
      end;
    end;
    // Lee Totales
    if NumPaso=3 then begin // TOTALES
      try
        if PosicionCargaActual<=MaxPosCarga then begin
          PosicionDispenActual:=0;
          repeat
            if PosicionDispenActual=0 then begin
              PosicionCargaActual:=1;
              PosicionDispenActual:=1;
            end
            else if PosicionDispenActual<TPosCarga[PosicionCargaActual].NoComb then
              inc(PosicionDispenActual)
            else begin
              Inc(PosicionCargaActual);
              PosicionDispenActual:=1;
            end;
            if PosicionCargaActual<=MaxPosCarga then begin
              if PosicionCargaActual<1 then
                PosicionCargaActual:=1;
              with TPosCarga[PosicionCargaActual] do begin
                if (estatus in [1,3]) and (swtotales[PosicionDispenActual]) then begin
                  if VersionPam1000='3' then
                    ComandoConsola('@10'+'0'+IntToClaveNum(PosicionCargaActual,2))
                  else
                    ComandoConsola('C'+IntToClaveNum(PosicionCargaActual,2)+IntToStr(TComb[PosicionDispenActual])+'1');
                  EsperaMiliSeg(100);
                  exit;
                end;
              end;
            end
            else if not SwEsperaRsp then begin
              NumPaso:=4;
              PrecioCombActual:=0;
            end;
          until (PosicionCargaActual>MaxPosCarga);
          if not SwEsperaRsp then begin
            NumPaso:=4;
            PrecioCombActual:=0;
          end;
        end
        else if not SwEsperaRsp then begin
          NumPaso:=4;
          PrecioCombActual:=0;
        end;
      except
        AgregaLog('ERROR PASO 3');
        NumPaso:=4;
        PrecioCombActual:=0;
      end;
    end;

    if (NumPaso=4) then begin
      try
        // Checa Comandos
        for xcmnd:=1 to 200 do if (TabCmnd[xcmnd].SwActivo)and(not TabCmnd[xcmnd].SwResp) then begin
          SwAplicaCmnd:=true;
          ss:=ExtraeElemStrSep(TabCmnd[xcmnd].Comando,1,' ');
          AgregaLog(TabCmnd[xcmnd].Comando);
          // CMND: PARO TOTAL
          if ss='PAROTOTAL' then begin
            rsp:='OK';
            ComandoConsola('E00');
            EsperaMiliSeg(100);
          end
          // CMND: RESET PAM
          else if ss='RESET' then begin
            rsp:='OK';
          end
          // ORDENA CARGA DE COMBUSTIBLE
          else if ss='OCC' then begin
            SnPosCarga:=StrToIntDef(ExtraeElemStrSep(TabCmnd[xcmnd].Comando,2,' '),0);
            xpos:=SnPosCarga;
            rsp:='OK';
            if (SnPosCarga in [1..MaxPosCarga]) then begin
              if TPosCarga[SnPosCarga].HoraPresetFluAct<>0 then begin
                SwAplicaCmnd:=false; // se reintenta cuando se cancele el preset de flujo
                if TabCmnd[xcmnd].SwNuevo then
                  TPosCarga[SnPosCarga].SwOCC:=false;
              end
              else if (TPosCarga[SnPosCarga].estatus in [1,5])or(TPosCarga[SnPosCarga].SwOCC) then begin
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
                    SnLitros:=0;
                    SnImporteStr:=ExtraeElemStrSep(TabCmnd[xcmnd].Comando,3,' ');
                    decImporteStr:=ExtraeElemStrSep(SnImporteStr,2,'.');
                    if (Length(decImporteStr)=5) and (FlujoPorVehiculo) then begin
                      TPosCarga[SnPosCarga].swflujovehiculo:=true;
                      flujoStr:=decImporteStr[3]+'.'+copy(decImporteStr,4,2);
                      if flujoStr='1.23' then
                        TPosCarga[SnPosCarga].flujovehiculo:=0
                      else
                        TPosCarga[SnPosCarga].flujovehiculo:=StrToInt(decImporteStr[3]);
                      SnImporte:=StrToFloat(copy(SnImporteStr,1,length(SnImporteStr)-3));
                    end
                    else
                      SnImporte:=StrToFLoat(ExtraeElemStrSep(TabCmnd[xcmnd].Comando,3,' '));
                    if SnImporte<>0 then begin
                      if VersionPam1000='3' then
                        rsp:=ValidaCifra(SnImporte,4,2)
                      else
                        rsp:=ValidaCifra(SnImporte,3,2);
                    end;
                  except
                    rsp:='Error en Importe';
                  end;
                  if rsp='OK' then begin
                    if (TPosCarga[SnPosCarga].estatus in [1,5,9]) then begin
                      ss:=ExtraeElemStrSep(TabCmnd[xcmnd].Comando,4,' ');
                      xcomb:=StrToIntDef(ss,0);
                      if TPosCarga[SnPosCarga].NoComb=2 then
                        if (TPosCarga[SnPosCarga].TComb[1]+TPosCarga[SnPosCarga].TComb[2]=5) then
                          xcomb:=0;
                      xp:=PosicionDeCombustible(xpos,xcomb);
                      if xp>0 then begin
                        Txp[SnPosCarga]:=xp;

                        if TPosCarga[SnPosCarga].swflujovehiculo then begin
                          ValorPamF:='80'+inttostr(SnPosCarga)+inttostr(xp)+inttostr(TPosCarga[SnPosCarga].flujovehiculo);

                          xprodauto:='000000';
                          with TPosCarga[SnPosCarga] do begin
                            for xc:=1 to NoComb do if xc in [1..4] then begin
                              xp:=TPosx[xc];
                              if xp in [1..6] then
                                xprodauto[xp]:='1';
                            end;
                          end;

                          if VersionPam1000<>'3' then
                            ss:='P'+IntToClaveNum(SnPosCarga,2)+'0'+'1'+'000'+ValorPAMF+'0'
                          else
                            ss:='@020'+IntToClaveNum(SnPosCarga,2)+'0'+'1'+'0'+ValorPAMF+xprodauto;
                          try
                            ComandosFijos:=True;
                            ComandoConsola(ss);
                            EsperaMiliseg(500);
                            ss:='E'+IntToClaveNum(SnPosCarga,2);
                            ComandoConsola(ss);
                            EsperaMiliseg(500);
                          finally
                            ComandosFijos:=False;
                          end;
                        end;

                        TPosCarga[SnPosCarga].finventa:=StrToIntDef(ExtraeElemStrSep(TabCmnd[xcmnd].Comando,5,' '),0);
                        if VersionPam1000='3' then
                          EnviaPreset3(rsp,xcomb)
                        else
                          EnviaPreset(rsp,xcomb);
                      end
                      else rsp:='Combustible no existe en esta posicion';
                    end
                    else begin
                      rsp:='Posicion de Carga no Disponible';
                    end;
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
          else if ss='OCL' then begin
            SnPosCarga:=StrToIntDef(ExtraeElemStrSep(TabCmnd[xcmnd].Comando,2,' '),0);
            xpos:=SnPosCarga;
            rsp:='OK';
            if (SnPosCarga in [1..MaxPosCarga]) then begin
              if TPosCarga[SnPosCarga].HoraPresetFluAct<>0 then begin
                SwAplicaCmnd:=false; // se reintenta cuando se cancele el preset de flujo
                if TabCmnd[xcmnd].SwNuevo then
                  TPosCarga[SnPosCarga].SwOCC:=false;
              end
              else if (TPosCarga[SnPosCarga].estatus in [1,5])or(TPosCarga[SnPosCarga].SwOCC) then begin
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
                    SnLitrosStr:=ExtraeElemStrSep(TabCmnd[xcmnd].Comando,3,' ');
                    decImporteStr:=ExtraeElemStrSep(SnLitrosStr,2,'.');
                    if (Length(decImporteStr)=5) and (FlujoPorVehiculo) then begin
                      TPosCarga[SnPosCarga].swflujovehiculo:=true;
                      flujoStr:=decImporteStr[3]+'.'+copy(decImporteStr,4,2);
                      if flujoStr='1.23' then
                        TPosCarga[SnPosCarga].flujovehiculo:=0
                      else
                        TPosCarga[SnPosCarga].flujovehiculo:=StrToInt(decImporteStr[3]);
                      SnLitros:=StrToFloat(copy(SnLitrosStr,1,length(SnImporteStr)-3));
                    end
                    else
                      SnLitros:=StrToFLoat(ExtraeElemStrSep(TabCmnd[xcmnd].Comando,3,' '));

                    if VersionPam1000='3' then
                      rsp:=ValidaCifra(SnLitros,4,2)
                    else
                      rsp:=ValidaCifra(SnLitros,3,2);
                    if rsp='OK' then
                      if (SnLitros<0.10) then
                        rsp:='Minimo permitido: 0.10 lts'
                  except
                    rsp:='Error en Litros';
                  end;
                  if rsp='OK' then begin
                    if (TPosCarga[SnPosCarga].estatus in [1,5,9]) then begin
                      ss:=ExtraeElemStrSep(TabCmnd[xcmnd].Comando,4,' ');
                      xcomb:=StrToIntDef(ss,0);
                      if TPosCarga[SnPosCarga].NoComb=2 then
                        if (TPosCarga[SnPosCarga].TComb[1]+TPosCarga[SnPosCarga].TComb[2]=5) then
                          xcomb:=0;
                      xp:=PosicionDeCombustible(xpos,xcomb);
                      if xp>0 then begin
                        Txp[SnPosCarga]:=xp;

                        if TPosCarga[SnPosCarga].swflujovehiculo then begin
                          ValorPamF:='80'+inttostr(SnPosCarga)+inttostr(xp)+inttostr(TPosCarga[SnPosCarga].flujovehiculo);

                          xprodauto:='000000';
                          with TPosCarga[SnPosCarga] do begin
                            for xc:=1 to NoComb do if xc in [1..4] then begin
                              xp:=TPosx[xc];
                              if xp in [1..6] then
                                xprodauto[xp]:='1';
                            end;
                          end;

                          if VersionPam1000<>'3' then
                            ss:='P'+IntToClaveNum(SnPosCarga,2)+'0'+'1'+'000'+ValorPAMF+'0'
                          else
                            ss:='@020'+IntToClaveNum(SnPosCarga,2)+'0'+'1'+'0'+ValorPAMF+xprodauto;
                          ComandoConsola(ss);
                          EsperaMiliseg(500);
                          ss:='E'+IntToClaveNum(SnPosCarga,2);
                          ComandoConsola(ss);
                          EsperaMiliseg(500);
                        end;

                        TPosCarga[SnPosCarga].finventa:=StrToIntDef(ExtraeElemStrSep(TabCmnd[xcmnd].Comando,5,' '),0);
                        if VersionPam1000='3' then
                          EnviaPreset3(rsp,0)
                        else
                          EnviaPreset(rsp,xcomb);
                      end
                      else rsp:='Combustible no existe en esta posicion';
                    end
                    else begin
                      rsp:='Posicion de Carga no Disponible';
                    end;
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
            xpos:=StrToIntDef(ExtraeElemStrSep(TabCmnd[xcmnd].Comando,2,' '),0);
            rsp:='OK';
            if (xpos in [1..MaxPosCarga]) then begin
              TPosCarga[xpos].tipopago:=StrToIntDef(ExtraeElemStrSep(TabCmnd[xcmnd].Comando,3,' '),0);
              if (TPosCarga[xpos].Estatus=3) then begin // EOT
                if (not TPosCarga[xpos].swcargando) then begin
                  TPosCarga[xpos].finventa:=0;
                  ss:='R'+IntToClaveNum(xpos,2); // VENTA COMPLETA
                  ComandoConsola(ss);
                  EsperaMiliSeg(100);
                end
                else begin
                  if (TPosCarga[xpos].swcargando)and(TPosCarga[xpos].Estatus=1) then begin
                    TPosCarga[xpos].swcargando:=false;
                    rsp:='OK';
                  end
                  else rsp:='Posicion no esta despachando';
                end;
              end
              else begin // EOT
                rsp:='Posicion aun no esta en fin de venta';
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
          // CMND: DESAUTORIZA VENTA DE COMBUSTIBLE
          else if (ss='DVC')or(ss='PARAR') then begin
            rsp:='OK';
            xpos:=strtointdef(ExtraeElemStrSep(TabCmnd[xcmnd].Comando,2,' '),0);
            if xpos in [1..MaxPosCarga] then begin
              if (TPosCarga[xpos].estatus in [2,9]) then begin
                ComandoConsola('E'+IntToClaveNum(xpos,2));
                EsperaMiliSeg(100);
                if ReautorizaPam='Si' then begin
                  TPosCarga[xpos].CmndOcc:='';
                  TPosCarga[xpos].HoraOcc:=now-1000*tmsegundo;
                end;
                if TPosCarga[xpos].estatus=9 then
                  TPosCarga[xpos].tipopago:=0;
              end;
            end;
          end
          else if (ss='REANUDAR') then begin
            rsp:='OK';
            xpos:=strtointdef(ExtraeElemStrSep(TabCmnd[xcmnd].Comando,2,' '),0);
            if xpos in [1..MaxPosCarga] then begin
              if (TPosCarga[xpos].estatus in [2,8]) then begin
                ComandoConsola('G'+IntToClaveNum(xpos,2));
                EsperaMiliSeg(100);
              end;
            end;
          end
          else if (ss='TOTAL') then begin
            rsp:='OK';
            xpos:=strtointdef(ExtraeElemStrSep(TabCmnd[xcmnd].Comando,2,' '),0);
            SwAplicaCmnd:=False;
            with TPosCarga[xpos] do begin
              if (TabCmnd[xcmnd].SwNuevo) and (not SwPidiendoTotales) and (SecondsBetween(Now,HoraTotales)>10) then begin
                AgregaLog('TOTALES EN TODAS LAS MANGUERAS');
                SwTotales[1]:=true;
                SwTotales[2]:=true;
                SwTotales[3]:=true;
                SwTotales[4]:=true;
              end
              else begin
                for i:=1 to nocomb do begin
                  swAllTotals:=True;
                  if SwTotales[i] then begin
                    swAllTotals:=False;
                    Break;
                  end;
                end;

                if (SwPidiendoTotales) and (SwTotales[PosActual]) and (SwDesp) and (SecondsBetween(Now,TabCmnd[xcmnd].hora)>=3) and (not swAllTotals) then begin
                  ToTalLitros[PosActual]:=ToTalLitros[PosActual]+volumen;
                  SwTotales[PosActual]:=False;
                  swAllTotals:=True;
                  SwDesp:=False;
                end;

                if swAllTotals then begin
                  rsp:='OK'+FormatFloat('0.000',ToTalLitros[1])+'|'+FormatoMoneda(ToTalLitros[1]*LPrecios[TCombx[1]])+'|'+
                                  FormatFloat('0.000',ToTalLitros[2])+'|'+FormatoMoneda(ToTalLitros[2]*LPrecios[TCombx[2]])+'|'+
                                  FormatFloat('0.000',ToTalLitros[3])+'|'+FormatoMoneda(ToTalLitros[3]*LPrecios[TCombx[3]])+'|';
                  HoraTotales:=Now;
                  SwAplicaCmnd:=True;
                end;
              end;
            end;
          end
          else if (ss='CPREC') then begin
            precios:=ExtraeElemStrSep(TabCmnd[xcmnd].Comando,2,' ');
            for i:=1 to NoElemStrSep(precios,'|') do begin
              precioComb:=StrToFloatDef(ExtraeElemStrSep(precios,i,'|'),-1);
              if precioComb<=0 then
                Continue;
              LPrecios[i]:=precioComb;
              if ValidaCifra(precioComb,2,2)='OK' then begin
                if precioComb>=0.01 then begin
                  ComandoConsolaBuff('X'+'00'+IntToStr(i)+'1'+'00'+IntToClaveNum(Trunc(precioComb*100+0.5),4)); // contado
                  ComandoConsolaBuff('X'+'00'+IntToStr(i)+'2'+'00'+IntToClaveNum(Trunc(precioComb*100+0.5),4)); // credito
                  if LigaCombs<>'' then begin
                    if i=StrToIntDef(ExtraeElemStrSep(LigaCombs,2,':'),0) then begin
                      combx:=StrToInt(ExtraeElemStrSep(LigaCombs,1,':'));
                      ComandoConsolaBuff('X'+'00'+IntToStr(combx)+'1'+'00'+IntToClaveNum(Trunc(precioComb*100+0.5),4)); // contado
                      ComandoConsolaBuff('X'+'00'+IntToStr(combx)+'2'+'00'+IntToClaveNum(Trunc(precioComb*100+0.5),4)); // credito
                    end;
                  end;
                end;
              end;
            end;
          end
          // CMND: ACTIVA FLUJO ESTANDAR
          else if ss='FLUSTD' then begin  // FLUJO ESTANDAR
            rsp:='OK';
            if TipoClb='6' then begin
              xpos:=0;
              repeat
                inc(xpos);
                if (TPosCarga[xpos].NoComb>1)and(xpos mod 2 = 1) then
                  TPosCarga[xpos].FluStd:=True;
              until (xpos>MaxPosCarga);
            end
            else if tipoclb='7' then begin
              for xpos:=1 to MaxPosCarga do begin
                if (xpos<=MaxPosCargaActiva) and (xpos mod 2 = 1) then begin
                  TPosCarga[xpos].FluAct:=True;
                  TPosCarga[xpos].FluActMang:=0;
                end;
              end;
            end
            else if (TipoClb='5') and FluMinCero then begin
              for xpos:=1 to MaxPosCarga do begin
                if (xpos<=MaxPosCargaActiva) then begin
                  TAdicf[xpos,1]:=trunc(TAdic31[xpos]*10+0.5);
                  TAdicf[xpos,2]:=trunc(TAdic32[xpos]*10+0.5);
                  TAdicf[xpos,3]:=trunc(TAdic33[xpos]*10+0.5);
                end;
              end;
              FluMin5:=False;
              ActivaFluActTodas;
            end
            else begin
              for xpos:=1 to MaxPosCarga do begin
                if (xpos<=MaxPosCargaActiva) then begin
                  TAdicf[xpos,1]:=trunc(TAdic31[xpos]*10+0.5);
                  TAdicf[xpos,2]:=trunc(TAdic32[xpos]*10+0.5);
                  TAdicf[xpos,3]:=trunc(TAdic33[xpos]*10+0.5);
                end;
              end;
              if TipoClb='2' then begin
                ValorPam1:='957'+inttostr(tagx[1])+inttostr(tagx[2]);   // Gasolina y Diesel (3 mangueras)
                ValorPam2:='9574'+inttostr(tagx[2]);                    // Solo Diesel
              end
              else if TipoClb='5' then
                ValorPam1:='93715'
              else begin
                ValorPam1:='9573'+inttostr(tagx[1]); // on ====
                ValorPam2:='9574'+inttostr(tagx[2]);
              end;
              xposstop:=0;xposstop2:=0;
              xpos:=0;
              repeat
                inc(xpos);
                if (TPosCarga[xpos].NoComb>1)and(TPosCarga[xpos].estatus=1) then
                  xPosStop:=xpos;
              until (xpos>MaxPosCarga)or((xPosStop>0));
              if xposstop=0 then
                xposstop:=1;
              if PosTarjeta2>0 then begin
                xpos:=PosTarjeta2-1;
                repeat
                  inc(xpos);
                  if (TPosCarga[xpos].NoComb>1)and(TPosCarga[xpos].estatus=1) then
                    xPosStop2:=xpos;
                until (xpos>MaxPosCarga)or((xPosStop2>0));
                if xPosStop2=0 then
                  xPosStop2:=PosTarjeta2;
              end;
              if ValorPAM1<>'' then begin
                xprodauto:='000000';
                with TPosCarga[xposstop] do begin
                  for xc:=1 to NoComb do if xc in [1..4] then begin
                    xp:=TPosx[xc];
                    if xp in [1..6] then
                      xprodauto[xp]:='1';
                  end;
                end;

                if VersionPam1000='3' then
                  ss:='@020'+IntToClaveNum(xposstop,2)+'010'+ValorPAM1+xprodauto
                else
                  ss:='P'+IntToClaveNum(xposstop,2)+'0'+'1'+'000'+ValorPAM1+'0';
                TPosCarga[xposstop].HoraPresetFlu:=Now;
                ComandoConsolaBuff(ss);
                EsperaMiliseg(300);
                ss:='E'+IntToClaveNum(xposstop,2);
                ComandoConsolaBuff(ss);
                EsperaMiliseg(200);
                if PosTarjeta2>0 then begin
                  xprodauto:='000000';
                  with TPosCarga[xPosStop2] do begin
                    for xc:=1 to NoComb do if xc in [1..4] then begin
                      xp:=TPosx[xc];
                      if xp in [1..6] then
                        xprodauto[xp]:='1';
                    end;
                  end;

                  if VersionPam1000='3' then
                    ss:='@020'+IntToClaveNum(xPosStop2,2)+'010'+ValorPAM1+xprodauto
                  else
                    ss:='P'+IntToClaveNum(xPosStop2,2)+'0'+'1'+'000'+ValorPAM1+'0';
                  TPosCarga[xPosStop2].HoraPresetFlu:=Now;
                  ComandoConsola(ss);
                  EsperaMiliseg(300);
                  ss:='E'+IntToClaveNum(xPosStop2,2);
                  ComandoConsola(ss);
                  EsperaMiliseg(200);
                end;
              end
              else xposstop:=0;
              xpos:=0;
              xPosStop2:=0;
              repeat
                inc(xpos);
                if (TPosCarga[xpos].NoComb=1)and(TPosCarga[xpos].estatus=1) then
                  xPosStop2:=xpos;
              until (xpos>MaxPosCarga)or((xPosStop2>0));
              if xposstop2>0 then begin
                if ValorPAM2<>'' then begin
                  xprodauto:='000000';
                  with TPosCarga[xposstop] do begin
                    for xc:=1 to NoComb do if xc in [1..4] then begin
                      xp:=TPosx[xc];
                      if xp in [1..6] then
                        xprodauto[xp]:='1';
                    end;
                  end;
                  if VersionPam1000='3' then
                    ss:='@020'+IntToClaveNum(xposstop2,2)+'010'+ValorPAM2+xprodauto
                  else
                    ss:='P'+IntToClaveNum(xposstop2,2)+'0'+'1'+'000'+ValorPAM2+'0';
                  TPosCarga[xposstop].HoraPresetFlu:=Now;
                  ComandoConsola(ss);
                  EsperaMiliseg(300);
                  ss:='E'+IntToClaveNum(xposstop2,2);
                  ComandoConsola(ss);
                  EsperaMiliseg(200);
                end
                else xposstop2:=0;
              end;
            end;
          end
          // CMND: ACTIVA FLUJO MINIMO
          else if ss='FLUMIN' then begin  // FLUJO MINIMO
            rsp:='OK';
            SwEspMin:=True;
            if tipoclb='6' then begin
              xpos:=0;
              repeat
                inc(xpos);
                if (TPosCarga[xpos].NoComb>1)and(xpos mod 2 = 1) then
                  TPosCarga[xpos].FluMin:=True;
              until (xpos>MaxPosCarga);
            end
            else if tipoclb='7' then begin
              for xpos:=1 to MaxPosCarga do begin
                if (xpos<=MaxPosCargaActiva) and (xpos mod 2 = 1) then begin
                  TAdic31[xpos]:=0;
                  TAdic32[xpos]:=0;
                  TAdic33[xpos]:=0;
                  TPosCarga[xpos].FluAct:=True;
                  TPosCarga[xpos].FluActMang:=0;
                  TPosCarga[xpos].FluMin:=True;
                end;
              end;
            end
            else if (TipoClb='5') and FluMinCero then begin
              FluMin5:=True;
              ActivaFluActTodas;
            end
            else begin
              if tipoclb='2' then
                ValorPam1:='95700'
              else if TipoClb='5' then
                ValorPam1:='92476'
              else
                ValorPam1:='95730';
              ValorPam2:='95740';
              xposstop:=0;
              xpos:=0;
              repeat
                inc(xpos);
                if (TPosCarga[xpos].NoComb>1)and(TPosCarga[xpos].estatus=1) then
                  if xposstop=0 then
                    xPosStop:=xpos;
              until (xpos>MaxPosCarga)or(xPosStop>0);
              if xposstop=0 then
                xposstop:=1;
              if PosTarjeta2>0 then begin
                xpos:=PosTarjeta2-1;
                repeat
                  inc(xpos);
                  if (TPosCarga[xpos].NoComb>1)and(TPosCarga[xpos].estatus=1) then
                    xPosStop2:=xpos;
                until (xpos>MaxPosCarga)or((xPosStop2>0));
                if xPosStop2=0 then
                  xPosStop2:=PosTarjeta2;
              end;
              if ValorPAM1<>'' then begin
                xprodauto:='000000';
                with TPosCarga[xposstop] do begin
                  for xc:=1 to NoComb do if xc in [1..4] then begin
                    xp:=TPosx[xc];
                    if xp in [1..6] then
                      xprodauto[xp]:='1';
                  end;
                end;

                if VersionPam1000='3' then
                  ss:='@020'+IntToClaveNum(xposstop,2)+'010'+ValorPAM1+xprodauto
                else
                  ss:='P'+IntToClaveNum(xposstop,2)+'0'+'1'+'000'+ValorPAM1+'0';
                TPosCarga[xposstop].HoraPresetFlu:=Now;
                ComandoConsola(ss);
                EsperaMiliseg(300);
                ss:='E'+IntToClaveNum(xposstop,2);
                ComandoConsola(ss);
                EsperaMiliseg(200);
                if PosTarjeta2>0 then begin
                  xprodauto:='000000';
                  with TPosCarga[xPosStop2] do begin
                    for xc:=1 to NoComb do if xc in [1..4] then begin
                      xp:=TPosx[xc];
                      if xp in [1..6] then
                        xprodauto[xp]:='1';
                    end;
                  end;

                  if VersionPam1000='3' then
                    ss:='@020'+IntToClaveNum(xPosStop2,2)+'010'+ValorPAM1+xprodauto
                  else
                    ss:='P'+IntToClaveNum(xPosStop2,2)+'0'+'1'+'000'+ValorPAM1+'0';
                  TPosCarga[xPosStop2].HoraPresetFlu:=Now;
                  ComandoConsola(ss);
                  EsperaMiliseg(300);
                  ss:='E'+IntToClaveNum(xPosStop2,2);
                  ComandoConsola(ss);
                  EsperaMiliseg(200);
                end;
              end
              else xposstop:=0;

              xposstop2:=0;
              xpos:=0;
              repeat
                inc(xpos);
                if (TPosCarga[xpos].NoComb=1)and(TPosCarga[xpos].estatus=1) then
                  if xposstop2=0 then
                    xPosStop2:=xpos;
              until (xpos>MaxPosCarga)or(xPosStop2>0);
              if xposstop2>0 then begin
                if ValorPAM2<>'' then begin
                  (*
                  ss2:=copy(ValorPAM2,1,length(ValorPAM2)-1);
                  ss:='P'+IntToClaveNum(xposstop2,2)+'0'+'1'+'000'+ss2+'0'+'0';
                  ComandoConsola(ss);
                  EsperaMiliseg(500);
                  ss:='E'+IntToClaveNum(xpos,2);
                  ComandoConsola(ss);
                  EsperaMiliseg(500);
                  *)
                end
                else xposstop2:=0;
              end;
              GuardarLog;
            end;
          end
          // CMND: ACTIVA FLUJO ESPECIAL GILBARCO
          else if ss='FLUACT' then begin  // FLUJO ESTANDAR
            rsp:='OK';
            FluMin5:=False;
            for xpos:=1 to MaxPosCarga do begin
              TPosCarga[xpos].FluAct:=True;
              TPosCarga[xpos].FluActMang:=0;
            end;
          end
          else if ss='ESTADI' then begin
            if (estado>0) and (not FluActOcupado) then begin
              rsp:='OK';
              if SwEspMin then
                GuardarLog;
            end
            else
              rsp:='Comandos en proceso';
          end
          else if ss='SIMADI' then begin
            for xpos:=1 to MaxPosCarga do begin
              TPosCarga[xpos].FluAct:=False;
              TPosCarga[xpos].FluActMang:=0;
              TPosCarga[xpos].HoraReaplicaFluAct:=0;
              TPosCarga[xpos].FluStd:=False;
              TPosCarga[xpos].FluMin:=False;
            end;
          end;
          // FIN FLU
          TabCmnd[xcmnd].SwNuevo:=false;
          if SwAplicaCmnd then begin
            if rsp='' then
              rsp:='OK';
            TabCmnd[xcmnd].SwResp:=true;
            TabCmnd[xcmnd].Respuesta:=rsp;
            RegistraUltimoFlujo(TabCmnd[xcmnd].Comando, rsp);
            AgregaLog(LlenaStr(TabCmnd[xcmnd].Comando,'I',40,' ')+' Respuesta: '+TabCmnd[xcmnd].Respuesta);
          end;
        end;
        if not SwEsperaRsp then
          NumPaso:=0;
      except
        AgregaLog('ERROR PASO 5');
        NumPaso:=0;
      end;
    end;
  finally
    Timer1.Enabled:=True;
  end;
end;

procedure TSQLPReader.EnviaPreset(var rsp:string;xcomb:integer);
var xpos,xp:integer;
    ss,NivelPrec:string;
    swlitros:boolean;
begin
  swlitros:=SnLitros>0.01;
  rsp:='OK';
  xpos:=SnPosCarga;
  if TPosCarga[xpos].SwDesHabilitado then begin
    if TPosCarga[xpos].estatus in [1,5,9] then
      AgregaLog('Preset no enviado Pos: '+IntToStr(xpos)+' - SwDesHabil='+BoolToStr(TPosCarga[xpos].SwDesHabilitado,True));
    rsp:='Posicion Bloqueada';
    exit;
  end;
  if not (TPosCarga[xpos].estatus in [1,5,9]) then begin
    rsp:='Posicion no Disponible';
    exit;
  end;
  if TPosCarga[xpos].estatus=9 then begin
    ComandoConsola('E'+IntToClaveNum(xpos,2));
    if ReautorizaPam='Si' then begin
      TPosCarga[xpos].CmndOcc:='';
      TPosCarga[xpos].HoraOcc:=now-1000*tmsegundo;
    end;
    Esperamiliseg(100);
  end;
  NivelPrec:='1';
  if not swlitros then begin // PRESET IMPORTE
    if (snimporte=0) then begin
      ss:='S'+IntToClaveNum(xpos,2);
      TPosCarga[xpos].ImportePreset:=999;
      TPosCarga[xpos].MontoPreset:='$ '+FormatoMoneda(999);
    end
    else begin
      ss:='P'+IntToClaveNum(xpos,2)+'0'+NivelPrec+'000'+FiltraStrNum(FormatFloat('000.00',snimporte))+'0';
      TPosCarga[xpos].ImportePreset:=SnImporte;
      TPosCarga[xpos].MontoPreset:='$ '+FormatoMoneda(SnImporte);
    end;
  end
  else begin // PRESET LITROS
    for xp:=1 to 4 do
      if CombustibleEnPosicion(xpos,xp)=xcomb then
        ss:='P'+IntToClaveNum(xpos,2)+'1'+NivelPrec+'00'+FiltraStrNum(FormatFloat('000.00',snlitros))+'0'+inttostr(xp);
    TPosCarga[xpos].ImportePreset:=SnLitros;
    TPosCarga[xpos].MontoPreset:=FormatoMoneda(SnLitros)+' lts';
  end;
  ComandoConsola(ss);
  EsperaMiliSeg(100);
  if ReautorizaPam='Si' then begin
    TPosCarga[xpos].CmndOcc:=ss;
    TPosCarga[xpos].HoraOcc:=now;
  end;
  TPosCarga[xpos].SwPreset:=true;
  TPosCarga[xpos].ImportePreset:=SnImporte;
end;

procedure TSQLPReader.EnviaPreset3(var rsp:string;xcomb:integer);
var xpos,xc,xp:integer;
    ss,xprodauto,NivelPrec:string;
    swlitros:boolean;
begin
  swlitros:=SnLitros>0.01;
  rsp:='OK';
  xpos:=SnPosCarga;
  if TPosCarga[xpos].SwDesHabilitado then begin
    if TPosCarga[xpos].estatus in [1,5,9] then
      AgregaLog('Preset no enviado Pos: '+IntToStr(xpos)+' - SwDesHabil='+BoolToStr(TPosCarga[xpos].SwDesHabilitado,True));
    rsp:='Posicion Deshabilitada';
    exit;
  end;
  if not (TPosCarga[xpos].estatus in [1,5,9]) then begin
    rsp:='Posicion no Disponible';
    exit;
  end;
  if TPosCarga[xpos].estatus=9 then begin
    ComandoConsola('E'+IntToClaveNum(xpos,2));
    if ReautorizaPam='Si' then begin
      TPosCarga[xpos].CmndOcc:='';
      TPosCarga[xpos].HoraOcc:=now-1000*tmsegundo;
    end;
    Esperamiliseg(100);
  end;
  NivelPrec:='1';
  xprodauto:='000000';
  with TPosCarga[xpos] do begin
    for xc:=1 to NoComb do if xc in [1..4] then begin
      xp:=TPosx[xc];
      if xcomb>0 then begin // un producto
        if TComb[xc]=xcomb then
          if xp in [1..6] then
            xprodauto[xp]:='1';
      end
      else xprodauto[xp]:='1';
    end;
  end;
  if not swlitros then begin // PRESET EN IMPORTE
    if (snimporte=0) then begin
      ss:='S'+IntToClaveNum(xpos,2);
      TPosCarga[xpos].ImportePreset:=999;
      TPosCarga[xpos].MontoPreset:='$ '+FormatoMoneda(999);
    end
    else begin
      ss:='@02'+'0'+IntToClaveNum(xpos,2)+'0'+NivelPrec+FiltraStrNum(FormatFloat('0000.00',snimporte))+xprodauto;
      TPosCarga[xpos].ImportePreset:=SnImporte;
      TPosCarga[xpos].MontoPreset:='$ '+FormatoMoneda(SnImporte);
    end;
  end
  else begin // PRESET EN LITROS
    ss:='@02'+'0'+IntToClaveNum(xpos,2)+'1'+NivelPrec+FiltraStrNum(FormatFloat('0000.00',snlitros))+xprodauto;
    TPosCarga[xpos].ImportePreset:=SnLitros;
    TPosCarga[xpos].MontoPreset:=FormatoMoneda(SnLitros)+' lts';
  end;
  ComandoConsola(ss);
  EsperaMiliSeg(300);
  if ReautorizaPam='Si' then begin
    TPosCarga[xpos].CmndOcc:=ss;
    TPosCarga[xpos].HoraOcc:=now;
  end;
  if SwError then begin
    rsp:='Error al Activar Posicion de Carga';
    exit;
  end;
  TPosCarga[xpos].SwPreset:=true;
  if not swlitros then
    AgregaLog('Importe Preset: '+Floattostr(SnImporte));
end;

function TSQLPReader.CombustibleEnPosicion(xpos,xposcarga:integer):integer;
var i:integer;
begin
  with TPosCarga[xpos] do begin
    result:=0;
    for i:=1 to NoComb do begin
      if TPosx[i]=xposcarga then
        result:=TComb[i];
    end;
  end;
end;

function TSQLPReader.MangueraEnPosicion(xpos,xposcarga:integer):integer;
var i:integer;
begin
  with TPosCarga[xpos] do begin
    result:=0;
    for i:=1 to NoComb do begin
      if TPosx[i]=xposcarga then
        result:=TMang[i];
    end;
  end;
end;

function TSQLPReader.ValidaCifra(xvalor:real;xenteros,xdecimales:byte):string;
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

function TSQLPReader.PosicionDeCombustible(xpos,xcomb:integer):integer;
var i:integer;
begin
  with TPosCarga[xpos] do begin
    result:=0;
    if xcomb>0 then begin
      for i:=1 to NoComb do begin
        if TCombx[i]=xcomb then
          result:=TPosx[i];
      end;
    end
    else result:=1;
  end;
end;

function TSQLPReader.AgregaPosCarga(posiciones: TlkJSONbase): string;
var
  i,j,k,xpos,xcomb,conPosicion:integer;
  dataPos:string;
  existe:boolean;
  mangueras:TlkJSONbase;
  cPos,cMang:string;
  posArr   : TlkJSONlist;
  posObj   : TlkJSONObject;
  hosesArr : TlkJSONlist;
  hoseObj  : TlkJSONObject;
begin
  try
    if not detenido then begin
      Result:='False|Es necesario detener el proceso antes de inicializar las posiciones de carga|';
      Exit;
    end;

    MaxPosCarga:=0;
    for i:=1 to 32 do with TPosCarga[i] do begin
      txp[i]:=1;
      for j:=1 to 3 do
        TAdicf[i,j]:=0;
      estatus:=-1;
      estatusant:=-1;
      NoComb:=0;
      SwInicio:=true;
      SwInicio2:=true;
      SwPreset:=false;
      Mensaje:='';
      importe:=0;
      volumen:=0;
      precio:=0;
      tipopago:=0;
      finventa:=0;
      Swnivelprec:=SwMapOff;
      SwCargando:=false;
      SwAutorizada:=false;
      SwAutorizando:=false;
      SwPidiendoTotales:=False;
      SwTotalesLeidos:=False;
      for j:=1 to MCxP do begin
        SwTotales[j]:=true;
        TotalLitros[j]:=0;
        swmapea[j]:=false;
        TMapa[j]:='';
      end;
      SwActivo:=false;
      SwDeshabilitado:=false;
      //SwArosMag:=false;
      //SwArosMag_stop:=false;
      SwOCC:=false;
      ContOcc:=0;
      HoraPresetFlu:=0;
      HoraReaplicaFluAct:=0;
      FluActMang:=0;
      HoraPresetFluAct:=0;
    end;

    // Se reutiliza el nodo PosCarga para no duplicarlo al reinicializar
    posArr := TlkJSONlist(rootJSON.Field['PosCarga']);
    if posArr = nil then begin
      posArr := TlkJSONlist.Create;
      TlkJSONobject(rootJSON).Add('PosCarga', posArr);
    end
    else
      while posArr.Count>0 do
        posArr.Delete(0);

    for i:=0 to posiciones.Count-1 do begin
      xpos:=posiciones.Child[i].Field['DispenserId'].Value;
      if xpos>MaxPosCarga then
        MaxPosCarga:=xpos;
      with TPosCarga[xpos] do begin
        SwDesp:=false;
        SwA:=false;
        SwPrec:=false;
        existe:=false;
        ModoOpera:='Prepago';
        esDiesel:=False;

        posObj := TlkJSONObject.Create;
        posObj.Add('DispenserId', xpos);
        posObj.Add('HoraOcc', FormatDateTime('yyyy-mm-dd',HoraOcc)+'T'+FormatDateTime('hh:nn',HoraOcc));
        posObj.Add('Manguera', 0);
        posObj.Add('Combustible', 0);
        posObj.Add('Estatus', 0);
        posObj.Add('Importe', 0);
        posObj.Add('Volumen', 0);
        posObj.Add('Precio', 0);
        hosesArr := TlkJSONlist.Create;

        mangueras:=posiciones.Child[i].Field['Hoses'];
        for j:=0 to mangueras.Count-1 do begin
          conPosicion:=mangueras.Child[j].Field['HoseId'].Value;
          if MapCombs<>'' then
            xcomb:=StrToInt(ExtraeElemStrSep(ExtraeElemStrSep(MapCombs,xpos,';'),conPosicion,','))
          else
            xcomb:=mangueras.Child[j].Field['ProductId'].Value;
          for k:=1 to NoComb do
            if TComb[k]=xcomb then
              existe:=true;

          if not existe then begin
            inc(NoComb);
            TComb[NoComb]:=xcomb;
            TCombx[NoComb]:=mangueras.Child[j].Field['ProductId'].Value;
            if (xcomb=3) then
              esDiesel:=True;            
            TMang[NoComb]:=conPosicion;
            if conPosicion>0 then
              TPosx[NoComb]:=conPosicion
            else if NoComb<=2 then
              TPosx[NoComb]:=NoComb
            else
              TPosx[NoComb]:=1;
            TMapa[NoComb]:='X'+IntToClaveNum(xpos,2)+IntToStr(xcomb)+IntToStr(conPosicion);
            SwMapea[NoComb]:=not SwMapOff;

            hoseObj := TlkJSONObject.Create;
            hoseObj.Add('HoseId', TMang[NoComb]);
            hoseObj.Add('ProductId', xcomb);
            hoseObj.Add('Total', 0);
            hosesArr.Add(hoseObj);
          end;
        end;
        posObj.Add('Hoses', hosesArr);
        posArr.Add(posObj);
      end;
    end;
  except
    on e:Exception do
      Result:='False|Excepcion: '+e.Message+'|';
  end;
end;

function TSQLPReader.IniciaPrecios(msj: string): string;
begin
  try
    if EjecutaComando('CPREC '+msj)>0 then
      Result:='True|'
    else
      Result:='False|No fue posible aplicar comando de cambio de precios|';
  except
    on e:Exception do
      Result:='False|Excepcion: '+e.Message+'|';
  end;
end;

function TSQLPReader.EjecutaComando(xCmnd:string):integer;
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

function TSQLPReader.AutorizarVenta(msj: string): string;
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

function TSQLPReader.DetenerVenta(msj: string): string;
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

function TSQLPReader.ReanudarVenta(msj: string): string;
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

function TSQLPReader.ActivaModoPrepago(msj: string): string;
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

function TSQLPReader.DesactivaModoPrepago(msj: string): string;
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

procedure TSQLPReader.Timer1Timer(Sender: TObject);
var ss:string;
//    i:integer;
begin
  try
  try
    if NumPaso>4 then
      NumPaso:=0;    
    if NumPaso>1 then begin
      if NumPaso=2 then begin // si esta en espera de respuesta ACK
        inc(ContEsperaPaso2);     // espera hasta 5 ciclos
        if ContEsperaPaso2>MaxEspera2 then begin
          ContEsperaPaso2:=0;
          LineaTimer:='.A00..';  // de lo contrario provoca un NAK para que continue
          ProcesaLinea;       // el proceso con la siguiente solicitud
        end;
      end;
      if NumPaso=3 then begin // si esta en espera de respuesta ACK
        inc(ContEsperaPaso3);     // espera hasta 5 ciclos
        if ContEsperaPaso3>MaxEspera3 then begin
          ContEsperaPaso3:=0;
          LineaTimer:='.N00..';  // de lo contrario provoca un NAK para que continue
          ProcesaLinea;       // el proceso con la siguiente solicitud
        end;
      end;
      if NumPaso=4 then begin // si esta en espera de respuesta ACK
        inc(ContEsperaPaso4);     // espera hasta 5 ciclos
        if ContEsperaPaso4>3 then begin
          ContEsperaPaso4:=0;
          LineaTimer:=idNak;  // de lo contrario provoca un NAK para que continue
          ProcesaLinea;       // el proceso con la siguiente solicitud
        end;
      end;
      if NumPaso=5 then begin
        inc(ContEsperaPaso5);     // espera hasta 5 ciclos
        if ContEsperaPaso5>10 then begin
          ContEsperaPaso5:=0;
          LineaTimer:=idNak;  // de lo contrario provoca un NAK para que continue
          ProcesaLinea;       // el proceso con la siguiente solicitud
        end;
      end;
      exit;
    end;

    // Espera en el paso 0 hasta que reciba respuesta
    if NumPaso=1 then begin
      inc(ContEspera1);
      if ContEspera1>10 then begin
      end
      else exit;
    end;

    NumPaso:=1;
    ss:='B00';

    ContEspera1:=0;
    ComandoConsola(ss);
  except
    AgregaLog('ERROR TIMER1');
  end;
  finally
    // Con el proceso corriendo el JSON se envia en cada ciclo; sin respuesta del bridge en 5 s se reconecta
    if conectado then begin
      if SecondsBetween(Now,horaAct)>=5 then
        ReconectaBridge
      else
        Responder(TlkJSON.GenerateText(rootJSON));
    end;
  end;
end;

function TSQLPReader.FinVenta(msj: string): string;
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

function TSQLPReader.TransaccionPosCarga(msj: string): string;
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

function TSQLPReader.EstadoPosiciones(msj: string): string;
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

function TSQLPReader.TotalesBomba(msj: string): string;
var
  xpos,xfolioCmnd,i:Integer;
  valor:string;
begin
  try
    xpos:=StrToIntDef(msj,-1);
    if xpos<1 then begin
      Result:='False|Favor de indicar correctamente la posicion de carga|';
      Exit;
    end;

    xfolioCmnd:=EjecutaComando('TOTAL'+' '+IntToStr(xpos));

    // Sin despacho desde la ultima lectura, el comando se resuelve con los totales en memoria
    if (xfolioCmnd>0) and (xpos<=MaxPosCarga) and (TPosCarga[xpos].SwTotalesLeidos) then begin
      for i:=1 to 200 do if (TabCmnd[i].SwActivo) and (TabCmnd[i].folio=xfolioCmnd) then begin
        with TPosCarga[xpos] do
          TabCmnd[i].Respuesta:='OK'+FormatFloat('0.000',ToTalLitros[1])+'|'+FormatoMoneda(ToTalLitros[1]*LPrecios[TCombx[1]])+'|'+
                                     FormatFloat('0.000',ToTalLitros[2])+'|'+FormatoMoneda(ToTalLitros[2]*LPrecios[TCombx[2]])+'|'+
                                     FormatFloat('0.000',ToTalLitros[3])+'|'+FormatoMoneda(ToTalLitros[3]*LPrecios[TCombx[3]])+'|';
        TabCmnd[i].SwNuevo:=false;
        TabCmnd[i].SwResp:=true;
        AgregaLog(LlenaStr(TabCmnd[i].Comando,'I',40,' ')+' Respuesta: '+TabCmnd[i].Respuesta);
        Break;
      end;
    end;

    valor:=IfThen(xfolioCmnd>0, 'True', 'False');

    Result:=valor+'|0|0|0|0|0|0|'+IntToStr(xfolioCmnd)+'|';
  except
    on e:Exception do
      Result:='False|Excepcion: '+e.Message+'|';
  end;
end;

function TSQLPReader.Detener: string;
begin
  try
    if estado=-1 then begin
      Result:='False|El proceso no se ha iniciado aun|';
      Exit;
    end;

    if not detenido then begin
      pSerial.Open:=False;
      Timer1.Enabled:=False;
      Timer2.Enabled:=True;
      detenido:=True;
      estado:=0;
      SetEstadoJSON(estado);
      Result:='True|';
    end
    else
      Result:='False|El proceso ya habia sido detenido|'
  except
    on e:Exception do
      Result:='False|'+e.Message+'|';
  end;
end;

function TSQLPReader.Iniciar: string;
var
  xpos: integer;
  haspObj: OleVariant;
  haspPath, haspResult, haspMessage: string;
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

    detenido:=False;
    estado:=1;
    SetEstadoJSON(estado);
    for xpos:=1 to MaxPosCarga do
      TPosCarga[xpos].SwTotalesLeidos:=False;
    Timer1.Enabled:=True;
    Timer2.Enabled:=False;
    numPaso:=0;

    if ConfAdic<>'' then
      FluStd(ConfAdic);

    Result:='True|';
  except
    on e:Exception do
      Result:='False|'+e.Message+'|';
  end;
end;

function TSQLPReader.Shutdown: string;
begin
  if estado>0 then
    Result:='False|El servicio esta en proceso, no fue posible detenerlo|'
  else begin
    ServiceThread.Terminate;
    Result:='True|';
  end;
end;

function TSQLPReader.ObtenerEstado: string;
begin
  Result:='True|'+IntToStr(estado)+'|';
end;

// Guarda la hora del ultimo FLUSTD o FLUACT aplicado
procedure TSQLPReader.RegistraUltimoFlujo(const comando, respuesta: string);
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

function TSQLPReader.GuardarLog:string;
begin
  try
    AgregaLog(InfoVersionModulo('UIGASPAM'));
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

function TSQLPReader.GuardarLogPetRes:string;
begin
  try
    AgregaLogPetRes(InfoVersionModulo('UIGASPAM'));
    ListaLogPetRes.SaveToFile(rutaLog+'\LogDispPetRes'+FiltraStrNum(FechaHoraToStr(Now))+'.txt');
    Result:='True|';
  except
    on e:Exception do
      Result:='False|Excepcion: '+e.Message+'|';
  end;
end;

function TSQLPReader.RespuestaComando(msj: string): string;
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

function TSQLPReader.ObtenerLog(r: Integer): string;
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

function TSQLPReader.ObtenerLogPetRes(r: Integer): string;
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

function TSQLPReader.ResultadoComando(xFolio:integer):string;
var i:integer;
begin
  Result:='*';
  for i:=1 to 200 do
    if (TabCmnd[i].folio=xfolio)and(TabCmnd[i].SwResp) then
      result:=TabCmnd[i].Respuesta;
end;

function TSQLPReader.Bloquear(msj: string): string;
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

function TSQLPReader.Desbloquear(msj: string): string;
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

function TSQLPReader.Inicializar(msj: string): string;
var
  js: TlkJSONBase;
  consolas,dispensarios,productos: TlkJSONbase;
  i,productID: Integer;
  datosPuerto,json,variables,variable:string;
begin
  try
    // Un INITIALIZE con el servicio ya inicializado lo reinicia con la nueva configuracion
    if estado>-1 then begin
      AgregaLog('INITIALIZE con servicio inicializado (estado '+IntToStr(estado)+'), se reinicializa');
      LiberaInicializacion;
    end;

    json:=ExtraeElemStrSep(msj,1,'|');
    variables:=ExtraeElemStrSep(msj,2,'|');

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

    digiVol:=2;
    digiPrec:=1;
    digiImp:=2;
    VersionPam1000:='3';
    PosTarjeta2:=0;
    ValidaMang:=False;
    AjustePAM:=False;
    for i:=1 to NoElemStrEnter(variables) do begin
      variable:=ExtraeElemStrEnter(variables,i);
      if UpperCase(ExtraeElemStrSep(variable,1,'='))='DECIMALESLITROS' then
        digiVol:=StrToInt(ExtraeElemStrSep(variable,2,'='))
      else if UpperCase(ExtraeElemStrSep(variable,1,'='))='DECIMALESPRECIO' then
        digiPrec:=StrToInt(ExtraeElemStrSep(variable,2,'='))
      else if UpperCase(ExtraeElemStrSep(variable,1,'='))='DECIMALESPESOS' then
        digiImp:=StrToInt(ExtraeElemStrSep(variable,2,'='))
      else if UpperCase(ExtraeElemStrSep(variable,1,'='))='SETUPPAM1000' then
        SetUpPAM1000:=ExtraeElemStrSep(variable,2,'=')
      else if UpperCase(ExtraeElemStrSep(variable,1,'='))='VERSIONPAM1000' then
        VersionPam1000:=ExtraeElemStrSep(variable,2,'=')
      else if UpperCase(ExtraeElemStrSep(variable,1,'='))='POSTARJETA2' then
        PosTarjeta2:=StrToInt(ExtraeElemStrSep(variable,2,'='))
      else if UpperCase(ExtraeElemStrSep(variable,1,'='))='VALIDARMANGUERA' then
        ValidaMang:=Trim(UpperCase(ExtraeElemStrSep(variable,2,'=')))='SI'
      else if UpperCase(ExtraeElemStrSep(variable,1,'='))='AJUSTEPAM' then
        AjustePAM:=Trim(UpperCase(ExtraeElemStrSep(variable,2,'=')))='SI';
    end;

    productos := js.Field['Products'];

    for i:=0 to productos.Count-1 do begin
      productID:=productos.Child[i].Field['ProductId'].Value;
      if productos.Child[i].Field['Price'].Value<0 then begin
        Result:='False|El precio '+IntToStr(productID)+' es incorrecto|';
        Exit;
      end;
      LPrecios[productID]:=productos.Child[i].Field['Price'].Value;
    end;

    PreciosInicio:=False;
    estado:=0;
    SetEstadoJSON(estado);
    Result:='True|';
  except
    on e:Exception do
      Result:='False|Excepcion: '+e.Message+'|';
  end;
end;

procedure TSQLPReader.LiberaInicializacion;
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
    TabCmnd[i].SwNuevo:=False;
  end;
  ListaCmnd.Clear;
  SwEsperaRsp:=False;
  ComandosFijos:=False;
  SwComandoB:=False;
  NumPaso:=0;
  for i:=1 to 4 do
    LPrecios[i]:=0;
  detenido:=True;
  estado:=-1;
  SetEstadoJSON(estado);
  Timer2.Enabled:=True;
end;

function TSQLPReader.Terminar: string;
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
    SetEstadoJSON(estado);
    Timer2.Enabled:=True;
    Result:='True|';
  end;
end;

function TSQLPReader.CRC16(Data: AnsiString): AnsiString;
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

function TSQLPReader.NoElemStrEnter(xstr:string):word;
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

function TSQLPReader.ExtraeElemStrEnter(xstr:string;ind:word):string;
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

function TSQLPReader.Login(mensaje: string): string;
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

function TSQLPReader.MD5(const usuario: string): string;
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

function TSQLPReader.Logout: string;
begin
  Token:='';
  Result:='True|';
end;

procedure TSQLPReader.GuardaLogComandos;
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

function TSQLPReader.FluMin: string;
begin
  if Licencia3Ok then begin
    try
      Result:='True|'+IntToStr(EjecutaComando('FLUMIN'))+'|';
    except
      on e:Exception do
        Result:='False|Error FLUMIN: '+e.Message+'|';
    end;
  end
  else
    Result:='False|Licencia CVL7 invalida|';
end;

function TSQLPReader.FluStd(msj: string): string;
var
  i,xpos:Integer;
  mangueras:string;
  config:TIniFile;  
begin
  if Licencia3Ok then begin
    try
      AgregaLog('TipoClb: '+TipoClb+', Mensaje: '+msj);

      if Trim(msj)<>'' then begin
        config:= TIniFile.Create(ExtractFilePath(ParamStr(0)) +'PDISPENSARIOS.ini');
        try
          config.WriteString('CONF','ConfAdic',msj);
        finally
          config.Free;
        end;
        if TipoClb[1] in ['5','6','7'] then begin
          for i:=1 to NoElemStrSep(msj,';') do begin
            xpos:=StrToInt(ExtraeElemStrSep(ExtraeElemStrSep(msj,i,';'),1,':'));
            mangueras:=ExtraeElemStrSep(ExtraeElemStrSep(msj,i,';'),2,':');
            TAdic31[xpos]:=StrToFloatDef(ExtraeElemStrSep(mangueras,1,','),0);
            TAdic32[xpos]:=StrToFloatDef(ExtraeElemStrSep(mangueras,2,','),0);
            TAdic33[xpos]:=StrToFloatDef(ExtraeElemStrSep(mangueras,3,','),0);
            AgregaLog('Flu1: '+FloatToStr(TAdic31[xpos])+', Flu2: '+FloatToStr(TAdic32[xpos])+', Flu3: '+FloatToStr(TAdic33[xpos]));
          end;
        end
        else
          for i:=1 to NoElemStrSep(msj,';') do
            tagx[i]:=StrToInt(ExtraeElemStrSep(msj,i,';'));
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

function TSQLPReader.FluAct(msj: string): string;
var
  i,xpos:Integer;
  mangueras:string;
begin
  if Licencia3Ok then begin
    try
      for i:=1 to NoElemStrSep(msj,';') do begin
        xpos:=StrToInt(ExtraeElemStrSep(ExtraeElemStrSep(msj,i,';'),1,':'));
        mangueras:=ExtraeElemStrSep(ExtraeElemStrSep(msj,i,';'),2,':');
        TAdic31[xpos]:=StrToFloatDef(ExtraeElemStrSep(mangueras,1,','),0);
        TAdic32[xpos]:=StrToFloatDef(ExtraeElemStrSep(mangueras,2,','),0);
        TAdic33[xpos]:=StrToFloatDef(ExtraeElemStrSep(mangueras,3,','),0);
        AgregaLog('Flu1: '+FloatToStr(TAdic31[xpos])+','+'Flu2: '+FloatToStr(TAdic32[xpos])+','+'Flu3: '+FloatToStr(TAdic33[xpos]));
      end;
      Result:='True|'+IntToStr(EjecutaComando('FLUACT'))+'|';
    except
      on e:Exception do
        Result:='False|Error FLUACT: '+e.Message+'|';
    end;
  end
  else
    Result:='False|Licencia CVL7 invalida|';
end;

function TSQLPReader.FluActOcupado: boolean;
var
  xpos, i: integer;
  cmd: string;
begin
  Result := False;
  for i := 1 to 200 do
    if TabCmnd[i].SwActivo and (not TabCmnd[i].SwResp) then
    begin
      cmd := ExtraeElemStrSep(TabCmnd[i].Comando, 1, ' ');
      if (cmd = 'FLUSTD') or (cmd = 'FLUMIN') or (cmd = 'FLUACT') then
      begin
        Result := True;
        Exit;
      end;
    end;
  // Las posiciones sin comunicacion no detienen el cambio de servicio
  for xpos := 1 to MaxPosCarga do
    with TPosCarga[xpos] do
      if (NoComb > 0) and (not SwDesHabilitado) and SwActivo and
         (FluAct or FluStd or FluMin or (HoraPresetFluAct <> 0)) then
      begin
        Result := True;
        Exit;
      end;
end;

procedure TSQLPReader.ActivaFluActTodas;
var
  xpos: integer;
begin
  for xpos := 1 to MaxPosCarga do
    with TPosCarga[xpos] do
    begin
      if (NoComb = 0) or SwDesHabilitado then
        Continue;
      if (TAdic31[xpos] > 0) or (TAdic32[xpos] > 0) or (TAdic33[xpos] > 0) then
      begin
        FluAct := True;
        FluActMang := 0;
        if FluMin5 then
          HoraReaplicaFluAct := 0;
      end;
    end;
end;

procedure TSQLPReader.ComandoConsolaBuff(ss: string);
begin
  if (ListaCmnd.Count=0)and(not SwEsperaRsp) then
    ComandoConsola(ss)
  else
    ListaCmnd.Add(ss);
end;

end.
