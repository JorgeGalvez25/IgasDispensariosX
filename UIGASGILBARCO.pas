unit UIGASGILBARCO;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, SvcMgr, Dialogs,
  ExtCtrls, OoMisc, AdPort, ScktComp, IniFiles, ActiveX, ComObj, ULIBGRAL, CRCs,
  IdHashMessageDigest, IdHash, uLkJSON, ULIBLICENCIAS;

const
  MCxP = 4;
  ValorX = '9573';
  ValorXD = '9574';
  ValorOn = '93715';
  ValorOff = '92476';

  pvLibre = 0;
  pvEsperaEspecial = 1;
  pvEsperaDisponible = 2;
  pvAutorizaVenta = 3;
  pvEsperaVenta = 4;
  pvError = 5;
  pvVenta = 6;
  pvRestaura = 7;
  pvEsperaRestauracion = 8;
  pvFinRestauracion = 9;
  pvCancelacion = 10;
  pvEnProceso = [pvEsperaEspecial, pvEsperaDisponible, pvAutorizaVenta,
    pvEsperaVenta, pvRestaura, pvEsperaRestauracion, pvFinRestauracion, pvCancelacion];

type
  TFlujoPos = array[1..32, 1..3] of Integer; // porcentaje por posicion y manguera (-1 = sin valor)
  // Preset 9,BB,M,P,% de TipoClb 8; Valor = P*10 + %
  TCmnd8 = record
    BB, M, Valor: Integer;
  end;

  TSQLGReader = class(TService)
    pSerial: TApdComPort;
    Timer1: TTimer;
    ClientSocket1: TClientSocket;
    Timer2: TTimer;
    procedure ServiceExecute(Sender: TService);
    procedure Timer1Timer(Sender: TObject);
    procedure pSerialTriggerData(CP: TObject; TriggerHandle: Word);
    procedure pSerialTriggerAvail(CP: TObject; Count: Word);
    procedure ClientSocket1Connect(Sender: TObject;
      Socket: TCustomWinSocket);
    procedure ClientSocket1Disconnect(Sender: TObject;
      Socket: TCustomWinSocket);
    procedure ClientSocket1Read(Sender: TObject; Socket: TCustomWinSocket);
    procedure Timer2Timer(Sender: TObject);
  private
    { Private declarations }
    UltimoFlujo: string;         // ultimo FLUSTD o FLUACT aplicado
    HoraUltimoFlujo: TDateTime;
    NumPaso: integer;
    iBytesEsperados: integer;
    bListo, bEndOfText, bLineFeed: boolean;
    wTriggerEOT, wTriggerLF: word;
    srespuesta: string;
    etTimeOut: EventTimer;
    PosCiclo, ls, ContadorAlarma, ContLeeVenta: Integer;
    SwAplicaCmnd, SwEspera, SwPasoBien: boolean;
    Transmitiendo: Boolean;
    HoraEspera, HoraArranque: TDateTime;
    CmndNuevo     :Boolean;
    conectado, respJson:Boolean;
    rootJSON : TlkJSONbase;
    socketResponse : TCustomWinSocket;
    function TransmiteComando(iComando, xNPos: integer; sDataBlock: string): boolean;
    function TransmiteComandoEsp(sDataBlock: string): boolean;
    function DataControlWordValue(chDataControlWord: char; iLongitud: integer): longint;
    function ValidaLRC(const sDatos: string): boolean;
    function ValidaFinDataBlock(const sDatos: string): boolean;
  public
    ListaLog: TStringList;
    ListaLogPetRes: TStringList;
    rutaLog: string;
    confPos: string;
    licencia: string;
    GSentinelKey: string;
    detenido: Boolean;
    estado: Integer;
  // CONTROL TRAFICO COMANDOS
    ListaCmnd: TStrings;
    LinCmnd: string;
    CharCmnd: char;
    SwEsperaRsp: boolean;
    ContEsperaRsp: integer;
    FolioCmnd: integer;
    ContadorTotPos, ContadorTot: Integer;
    DecimalesGilbarco: Integer;
    DigGilbarco: string;
    TipoClb: string;
    ConfAdic: string;
    DieselAdic: Boolean;
    PermiteModoNormal: Boolean;

    GtwDivPresetLts,        // Divisor preset litros           **
    GtwDivPresetPesos,      // Divisor preset pesos            **
    GtwDivPrecio,           // Divisor precio para lecturas y cambio de precios       **
    GtwDivImporte,          // Divisor importe para lecturas y ventas                 **
    GtwDivLitros,           // Divisor litros para ventas                             **
    GtwDivTotLts,           // Divisor totales litros     **
    GtwDivTotImporte,       // Divisor totales pesos      **
    GtwTimeOut,             // Timeout miliseg
    GtwTiempoCmnd: integer; // Tiempo entre comandos miliseg

    horaLog: TDateTime;
    minutosLog: Integer;
    xTurnoSocket:Integer;

    function GetServiceController: TServiceController; override;
    procedure AgregaLog(lin: string);
    procedure AgregaLogPetRes(lin: string);
    procedure Responder(resp:string);
    function FechaHoraExtToStr(FechaHora: TDateTime): string;
    function CRC16(Data: string): string;
    function MD5(const usuario: string): string;
    function EjecutaComando(xCmnd: string; folio:Integer=0): integer;
    function ResultadoComando(xFolio: integer): string;
    function IniciaPSerial(datosPuerto: string): string;
    function AgregaPosCarga(posiciones: TlkJSONbase): string;
    function NoElemStrEnter(xstr: string): word;
    function ExtraeElemStrEnter(xstr: string; ind: word): string;
    function ValidaCifra(xvalor: real; xenteros, xdecimales: byte): string;
    procedure Bloquear(folio:Integer; msj: string);
    procedure Desbloquear(folio:Integer; msj: string);
    procedure Detener(folio:Integer);
    procedure Iniciar(folio:Integer);
    procedure Shutdown(folio:Integer);
    procedure AutorizarVenta(folio:Integer; msj: string);
    procedure DetenerVenta(folio:Integer; msj: string);
    procedure ReanudarVenta(folio:Integer; msj: string);
    procedure RespuestaComando(folio:Integer; msj: string);
    procedure ObtenerLog(folio:Integer; r: Integer);
    procedure ObtenerLogPetRes(folio:Integer; r: Integer);
    procedure ActivaModoPrepago(folio:Integer; msj:string);
    procedure DesactivaModoPrepago(folio:Integer; msj:string);
    procedure FinVenta(folio:Integer; msj: string);
    procedure Terminar(folio:Integer);
    procedure IniciaPrecios(folio:Integer; msj:string);
    procedure Inicializar(folio:Integer; msj: string);
    procedure LiberaInicializacion;
    procedure GuardarLog(folio:Integer);
    procedure RegistraUltimoFlujo(const comando, respuesta: string);
    procedure GuardarLogPetRes(folio:Integer);
    procedure TotalesBomba(folio:Integer; msj: string);
    procedure Login(folio:Integer; mensaje:string);
    procedure Logout(folio:Integer);    
    function CombustibleEnPosicion(xpos, xpc: integer): integer;
    function PosicionDeCombustible(xpos, xcomb: integer): integer;
    function CambiaPrecio6(xNPos, xNMang, xNPrec: integer; rPrecio: real): boolean;
    function CambiaPrecio8(xNPos, xNMang, xNPrec: integer; rPrecio: real): boolean;
    function DameTotales6(xNPos: integer; var rTotalizadorLitros1, rTotalizadorPesos1, rTotalizadorLitros2, rTotalizadorPesos2, rTotalizadorLitros3, rTotalizadorPesos3: real): boolean;
    function DameTotales8(xNPos: integer; var rTotalizadorLitros1, rTotalizadorPesos1, rTotalizadorLitros2, rTotalizadorPesos2, rTotalizadorLitros3, rTotalizadorPesos3: real): boolean;
    function DameLecturas6(xNPos: integer; var xNMang: integer; var rLitros, rPrecio, rPesos: real): boolean;
    function DameLecturas8(xNPos: integer; var xNMang: integer; var rLitros, rPrecio, rPesos: real): boolean;
    function DameVentaProceso6(xNPos: integer; var rPesos: real): boolean;
    function DameVentaProceso8(xNPos: integer; var rPesos: real): boolean;
    function EnviaPresetBomba6(xNPos, xNMang, xNPrec: integer; rPesos, rLitros: real): boolean;
    function EnviaPresetBomba6x(xNPos:integer; rPesos: real) : boolean;
    function EnviaPresetBomba8(xNPos, xNMang, xNPrec: integer; rPesos, rLitros: real): boolean;
    function DameEstatus(PosCarga: integer): integer;
    function Autoriza(PosCarga: integer): boolean;
    function DetenerDespacho(xNPos: integer): boolean;
    function ReanudaDespacho(PosCarga: integer): boolean;
    function PonNivelPrecio(xNPos, xNPrec: integer): boolean;
    procedure MandaFlujoPos(xpos,xvalor:integer);
    function EnviaPresetFlu(xpos: integer; xsube: boolean): boolean;
    function EnviaPresetFluAct(xpos, xmang: integer; rpesos: real): boolean;
    procedure ProcesaPresetVehiculo(xpos, estatusRecibido: integer);
    function IniciaPresetVehiculo(xpos, xmang: integer; pesos, litros: real): string;
    procedure CargaFlujoAct;
    procedure CargaFlujoBase(const texto: string);
    procedure GuardaFlujoBase;
    function Importe9(xbb, xmang, xvalor: integer): real;
    function ValorObjetivo8(xpos, xmang: integer): integer;
    function CodigoProteccion8(const valores: string): integer;
    function Cola8Ocupada: boolean;
    function HayFlujoVehiculo: boolean;
    procedure CalculaCola8;
    procedure AplicaCmnd8(const cmd: TCmnd8);
    procedure ProcesaFlujo8(xpos: integer);
    procedure ProgramaReaplicaFluAct(xpos, xmang: integer);
    procedure ReaplicaFluAct(xpos: integer);
    procedure EstatusDispensarios;
    procedure ProcesaComandos;
    procedure AvanzaPosCiclo;
    procedure DespliegaMemo4(lin: string);
    procedure FluStd(folio:Integer; msj: string);
    procedure FluMin(folio:Integer);
    procedure FluAct(folio:Integer; msj: string);
    procedure ActualizaCampoJSON(xpos:Integer; campo:string; valor:Variant);
    procedure AddPeticionJSON(const aFolio: Integer; const aResultado : string);
    procedure ApplyTotalLitrosToJSON(const xpos: Integer; const TotalLitros: array of Real);
    procedure SetEstadoJSON(const AEstado: Integer);    
    { Public declarations }
  end;

type
  tiposcarga = record
    SwDesHabil: boolean;
    SwRevisaAutorizadoRun: boolean; // Primera lectura valida despues de Run
    DigitosGilbarco, DivImporte, DivLitros, estatus, estatusant: integer;
    importe, volumen, precio: real;
    Isla, PosActual, xCiclo: integer; // Posicion del combustible en proceso: 1..NoComb
    NoComb: integer; // Cuantos combustibles hay en la posicion
    TComb: array[1..MCxP] of integer; // Claves de los combustibles
    TPosx: array[1..MCxP] of integer;
    TMang: array[1..MCxP] of integer;
    TotalLitros: array[1..MCxP] of real;

    TCambioPrecN1: array[1..MCxP] of boolean;
    TCambioPrecN2: array[1..MCxP] of boolean;
    TNuevoPrec: array[1..MCxP] of real;

    MontoPreset: string;
    ImportePreset: real;

    swprec, swcargando: boolean;
    ModoOpera: string[8];
    TipoPago: integer;
    EsperaFinVenta: integer;

    SwFinVenta, SwLeeVenta, SwTotales, SwNivelPrecio, SwCambiaPrecio, SwPreset: boolean;
    HoraNivelPrecio: TDateTime;

    StFluPos,
    FallosEstat: integer;   // Sondeos de estatus seguidos sin respuesta
    HoraOcc: TDateTime;
    CombActual: Integer;
    MangActual: Integer;
    HoraTotales:TDateTime;
    SwTotalesLeidos: boolean; // totales en memoria sin despacho posterior
    EsDiesel:Boolean;
    SinComunicacion: Boolean;
    HoraDesconexion: TDateTime;
    FluAct: Boolean;
    FluActPendiente: array[1..3] of Boolean; // incluye porcentaje cero explicito
    FluActConfigurado: array[1..3] of Boolean; // distingue cero explicito de ausencia de FLUACT
    FluActMang: Integer;         // manguera de FLUACT en proceso (0 = ninguna)
    HoraPresetFluAct: TDateTime; // marca de tiempo del preset/autorizacion de esa manguera
    HoraReaplicaFluAct: array[1..3] of TDateTime; // proxima reaplicacion del porcentaje (0 = sin programar)
    swflujovehiculo: Boolean;    // hay un flujo por vehiculo pendiente de cerrar
    flujovehiculo: Integer;      // digito de vehiculo (0-9) extraido del OCC/OCL
    // Secuencia por posicion; constantes pv* describen cada etapa.
    PasoPresetVehiculo: Integer;
    MangPresetVehiculo: Integer;
    PesosPresetVehiculo, LitrosPresetVehiculo: real;
    HoraPresetVehiculo: TDateTime;
    ValorFlujoOriginal: real;
  end;

  RegCmnd = record
    SwActivo: boolean;
    folio: integer;
    hora: TDateTime;
    Comando: string[80];
    SwResp, SwNuevo: boolean;
    Respuesta: string[80];
  end;

const
  idSTX = #2;
  idETX = #3;
  idACK = #6;
  idNAK = #21;
  MaximoDePosiciones = 32;
  NivelPrecioContado = '1';
  NivelPrecioCredito = '2';
  MaxEsperaRsp = 5;
  MaxEspera2 = 20;
  MaxEspera3 = 10;
  MaxIntentosLRC = 3;
  MaxFallasEstatus = 3;   // Sondeos sin respuesta antes de reportar sin comunicacion
  // TipoClb 8 (version 4064): BB 1..16 o 17 = todas, M 1..3 o 5 = todas
  MaxPos8 = 16;
  PosTodas8 = 17;
  MangTodas8 = 5;
  MaxCola8 = 64;

type
  TMetodos = (NOTHING_e, INITIALIZE_e, PARAMETERS_e, LOGIN_e, LOGOUT_e, PRICES_e, AUTHORIZE_e, STOP_e, START_e, SELFSERVICE_e, FULLSERVICE_e, BLOCK_e, UNBLOCK_e,
              PAYMENT_e, HALT_e, RUN_e, SHUTDOWN_e, TERMINATE_e, STATE_e, TRACE_e, SAVELOGREQ_e, RESPCMND_e, LOG_e, LOGREQ_e, EJECCMND_e, FLUSTD_e, FLUMIN_e, FLUACT_e, TOTALS_e);

var
  SQLGReader: TSQLGReader;
  Token: string;
  PreciosInicio: Boolean;
  MaxPosCarga: integer;
  TPosCarga: array[1..32] of tiposcarga;
  TabCmnd: array[1..200] of RegCmnd;
  LPrecios: array[1..4] of Double;
  TAdicf: array[1..32, 1..3] of integer;
  Tagx: array[1..3] of integer;
  Swflu       :boolean;
  EstatusAct, EstatusAnt: string;
  StFlu,PosFlu,StCiclo,CombPendiente:integer;
  SwEspMinimoCerrar,ReintentoFlu:Boolean;
  HoraFlu:TDateTime;
  FlujoPorVehiculo:Boolean;
  // TipoClb 8
  ProtGilbarco: Integer;                        // proteccion 0 ninguna, 1 5 lts, 2 10 lts, 3 20 lts, 4 20 lts con curva
  FluMin8: Boolean;                             // flujo en minimo (0%)
  Recalcula8: Boolean;                          // hay que recalcular los comandos pendientes
  TAplicado8: array[1..32, 1..3] of Integer;    // P*10+% aplicado en el dispensario (-1 = desconocido)
  Cola8: array[1..MaxCola8] of TCmnd8;
  NCola8, PosCola8, ICola8: Integer;            // comandos pendientes; posicion e indice del comando en proceso
  MinutosReaplicaFluAct: Integer;               // minutos entre reaplicaciones de FLUACT (TipoClb 5 y 8)
  Licencia3Ok: Boolean;
  Servicio: TService;

implementation

uses
  TypInfo, StrUtils, Variants, DateUtils, Math, UVersionModulo;

{$R *.DFM}


function BcdToInt(xBCD: string): integer;   // Convierte un BCD a Integer
var
  xValor, xMult, i: integer;
begin
  xValor := 0;
  xMult := 1;
  for i := 1 to length(xBCD) do
  begin
    xValor := xValor + (ord(xBCD[i]) and $0F) * xMult;
    xMult := xMult * 10;
  end;
  result := xValor;
end;

function BcdToStr(xValor: string): string;    // Convierte BCD a String
var
  xBCD: string;
  i: integer;
begin
  xBCD := '';
  for i := length(xValor) downto 1 do
  try
    xBCD := xBCD + char($E0 + strtoint(xValor[i]));
  except
    xBCD := '';
  end;
  result := xBCD;
end;

function DLChar(s: string): char;    // Longitud de String en Character
var
  iDL: integer;
begin
  iDL := (length(s) + 2) xor $FF + 1;
  result := char($E0 + iDL and $0F);
end;

function LoNibbleChar(ch: char): byte;
begin
  result := ord(ch) and $0F;
end;

function HiNibbleChar(ch: char): byte;
begin
  result := (ord(ch) shr 4) and $0F;
end;

function LrcCheckChar(s: string): char;
var
  iLRC, i: integer;
begin
  iLRC := 0;
  for i := 1 to length(s) do
    iLRC := iLRC + ord(s[i]) and $0F;
  iLRC := iLRC xor $F + 1;
  result := char($E0 + iLRC and $F);
end;

procedure ServiceController(CtrlCode: DWord); stdcall;
begin
  SQLGReader.Controller(CtrlCode);
end;

function TSQLGReader.GetServiceController: TServiceController;
begin
  Result := ServiceController;
end;

procedure TSQLGReader.ServiceExecute(Sender: TService);
var
  config: TIniFile;
  lic: string;
  razonSocial, licAdic: string;
  esLicTemporal: Boolean;
  fechaVenceLic: TDateTime;
  i, j: Integer;
begin
  try
    Servicio:=Sender;
    config := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'PDISPENSARIOS.ini');
    rutaLog := config.ReadString('CONF', 'RutaLog', 'C:\ImagenCo');
    ClientSocket1.Host:=ExtraeElemStrSep(config.ReadString('CONF','ServidorSocket','127.0.0.1:1004'), 1, ':');
    ClientSocket1.Port:=StrToInt(ExtraeElemStrSep(config.ReadString('CONF','ServidorSocket','127.0.0.1:1004'), 2, ':'));
    licencia := config.ReadString('CONF', 'Licencia', '');
    GSentinelKey := licencia;
    minutosLog := StrToInt(config.ReadString('CONF', 'MinutosLog', '0'));
    DigGilbarco:=config.ReadString('CONF','DigitosGilbarco','');
    PermiteModoNormal:=config.ReadString('CONF','PermiteModoNormal','No')='Si';
    TipoClb := config.ReadString('CONF', 'TipoClb', '1');
    ConfAdic := config.ReadString('CONF', 'ConfAdic', '');
    DieselAdic := UpperCase(config.ReadString('CONF', 'DieselAdic', ''))='SI';
    FlujoPorVehiculo := UpperCase(config.ReadString('CONF', 'FlujoPorVehiculo', ''))='SI';
    ProtGilbarco := StrToIntDef(config.ReadString('CONF', 'ProtGilbarco', '0'), 0);
    if not (ProtGilbarco in [0..4]) then
      ProtGilbarco := 0;
    MinutosReaplicaFluAct := StrToIntDef(config.ReadString('CONF', 'MinutosReaplicaFluAct', '60'), 60);
    if MinutosReaplicaFluAct < 1 then
      MinutosReaplicaFluAct := 60;
    for i := 1 to 32 do
      for j := 1 to 3 do
        TAplicado8[i, j] := -1;
    Randomize;
    ListaCmnd := TStringList.Create;
    detenido := True;
    estado := -1;
    horaLog := Now;
    HoraArranque:=Now;
    ListaLog := TStringList.Create;
    ListaLogPetRes := TStringList.Create;
    rootJSON:=TlkJSONObject.Create;
    SetEstadoJSON(estado);

    //LicenciaAdic
    razonSocial := config.ReadString('CONF', 'RazonSocial', '');
    licAdic := config.ReadString('CONF', 'LicCVL7', '');
    esLicTemporal := config.ReadString('CONF', 'LicCVL7FechaVence', '') <> '';
    fechaVenceLic := StrToDateDef(config.ReadString('CONF', 'LicCVL7FechaVence', '01/01/1900'), 0);

    try
      Licencia3Ok := LicenciaValida2(razonSocial, 'CVL7', '3.1', 'Abierta', licAdic, 1, esLicTemporal, fechaVenceLic);
    except
      Licencia3Ok := false;
    end;

    if not Licencia3Ok then
      ListaLog.Add('Datos Licencia CVL7 invalida: ' + razonSocial + '-' + licAdic + '-' + BoolToStr(esLicTemporal) + '-' + DateToStr(fechaVenceLic));

    while not Terminated do
      ServiceThread.ProcessRequests(True);
    ClientSocket1.Active := False;
  except
    on e: exception do
    begin
      ListaLog.Add('Error al iniciar servicio: ' + e.Message);
      ListaLog.SaveToFile(rutaLog + '\LogDispPetRes' + FiltraStrNum(FechaHoraToStr(Now)) + '.txt');
      GuardarLog(0);
      if ListaLogPetRes.Count > 0 then
        GuardarLogPetRes(0);
    end;
  end;
end;

procedure TSQLGReader.AgregaLog(lin: string);
var
  lin2: string;
  i: integer;
begin
  lin2 := FechaHoraExtToStr(now) + ' ';
  for i := 1 to length(lin) do
    case lin[i] of
      #1:
        lin2 := lin2 + '<SOH>';
      #2:
        lin2 := lin2 + '<STX>';
      #3:
        lin2 := lin2 + '<ETX>';
      #6:
        lin2 := lin2 + '<ACK>';
      #21:
        lin2 := lin2 + '<NAK>';
      #23:
        lin2 := lin2 + '<ETB>';
    else
      lin2 := lin2 + lin[i];
    end;
  while ListaLog.Count > 10000 do
    ListaLog.Delete(0);
  ListaLog.Add(lin2);
end;

procedure TSQLGReader.AgregaLogPetRes(lin: string);
var
  lin2: string;
  i: integer;
begin
  lin2 := FechaHoraExtToStr(now) + ' ';
  for i := 1 to length(lin) do
    case lin[i] of
      #1:
        lin2 := lin2 + '<SOH>';
      #2:
        lin2 := lin2 + '<STX>';
      #3:
        lin2 := lin2 + '<ETX>';
      #6:
        lin2 := lin2 + '<ACK>';
      #21:
        lin2 := lin2 + '<NAK>';
      #23:
        lin2 := lin2 + '<ETB>';
    else
      lin2 := lin2 + lin[i];
    end;
  while ListaLogPetRes.Count > 10000 do
    ListaLogPetRes.Delete(0);
  ListaLogPetRes.Add(lin2);
end;

procedure TSQLGReader.Responder(resp: string);
begin
  try
    if Assigned(socketResponse) then begin
      socketResponse.SendText(resp);
      socketResponse:=nil;
    end
    else
      ClientSocket1.Socket.SendText(resp);

    AgregaLogPetRes('E '+resp);
  except
    on e:Exception do begin
      AgregaLogPetRes('False|Excepcion: '+e.Message+'|');
      GuardarLogPetRes(0);
    end;
  end;
end;

function TSQLGReader.FechaHoraExtToStr(FechaHora: TDateTime): string;
begin
  result := FechaPaq(FechaHora) + ' ' + FormatDatetime('hh:mm:ss.zzz', FechaHora);
end;

function TSQLGReader.CRC16(Data: string): string;
var
  aCrc: TCRC;
  pin: Pointer;
  insize: Cardinal;
begin
  insize := Length(Data);
  pin := @Data[1];
  aCrc := TCRC.Create(CRC16Desc);
  aCrc.CalcBlock(pin, insize);
  Result := UpperCase(IntToHex(aCrc.Finish, 4));
  aCrc.Destroy;
end;

function TSQLGReader.MD5(const usuario: string): string;
var
  idmd5: TIdHashMessageDigest5;
  hash: T4x4LongWordRecord;
begin
  idmd5 := TIdHashMessageDigest5.Create;
  hash := idmd5.HashValue(usuario);
  Result := idmd5.AsHex(hash);
  Result := AnsiLowerCase(Result);
  idmd5.Destroy;
end;

function TSQLGReader.EjecutaComando(xCmnd: string; folio:Integer=0): integer;
var
  ind: integer;
begin
  // busca un registro disponible
  ind := 0;
  repeat
    inc(ind);
    if (TabCmnd[ind].SwActivo) and ((now - TabCmnd[ind].hora) > tmMinuto) then
    begin
      TabCmnd[ind].SwActivo := false;
      TabCmnd[ind].SwResp := false;
      TabCmnd[ind].SwNuevo := true;
    end;
  until (not TabCmnd[ind].SwActivo) or (ind > 200);
  // Si no lo encuentra se sale
  if ind > 200 then
  begin
    result := 0;
    exit;
  end;
  // envia el comando
  with TabCmnd[ind] do
  begin
    inc(FolioCmnd);
    if FolioCmnd <= 0 then
      FolioCmnd := 1;
    Folio := FolioCmnd;
    hora := Now;
    SwActivo := true;
    comando := xCmnd;
    SwResp := false;
    Respuesta := '';
    TabCmnd[ind].SwNuevo := true;
    CmndNuevo:=True;
  end;

  if folio>0 then
    AddPeticionJSON(folio, 'True|'+IntToStr(FolioCmnd));

  Result := FolioCmnd;
end;

function TSQLGReader.ResultadoComando(xFolio: integer): string;
var
  i: integer;
begin
  Result := '*';
  for i := 1 to 200 do
    if (TabCmnd[i].folio = xFolio) and (TabCmnd[i].SwResp) then
      result := TabCmnd[i].Respuesta;
end;

function TSQLGReader.CombustibleEnPosicion(xpos, xpc: integer): integer;
var
  i: integer;
begin
  with TPosCarga[xpos] do
  begin
    result := 0;
    for i := 1 to NoComb do
    begin
      if TPosx[i] = xpc then
        result := TComb[i];
    end;
  end;
end;

function TSQLGReader.PosicionDeCombustible(xpos, xcomb: integer): integer;
var
  i: integer;
begin
  with TPosCarga[xpos] do
  begin
    result := 0;
    if xcomb > 0 then
    begin
      for i := 1 to NoComb do
      begin
        if TComb[i] = xcomb then
          result := TPosx[i];
      end;
    end;
  end;
end;

function TSQLGReader.CambiaPrecio6(xNPos, xNMang, xNPrec: integer; rPrecio: real): boolean;
var
  sPriceLevel, sDataBlock: string;
begin
  if (xNPrec = 1) then
    sPriceLevel := #$F4
  else
    sPriceLevel := #$F5;
  sDataBlock := sPriceLevel + #$F6 + chr($E0 + xNMang - 1) + #$F7 + BcdToStr(format('%4.4d', [round(rPrecio * GtwDivPrecio)])) + #$FB;
  sDataBlock := #$FF + DLChar(sDataBlock) + sDataBlock;
  sDataBlock := sDataBlock + LrcCheckChar(sDataBlock) + #$F0;
  result := (TransmiteComando($20, xNPos, sDataBlock));
end;

function TSQLGReader.CambiaPrecio8(xNPos, xNMang, xNPrec: integer; rPrecio: real): boolean;
var
  sPriceLevel, sDataBlock: string;
begin
  if (xNPrec = 1) then
    sPriceLevel := #$F4
  else
    sPriceLevel := #$F5;
  sDataBlock := sPriceLevel + #$F6 + chr($E0 + xNMang - 1) + #$F7 + BcdToStr(format('%6.6d', [round(rPrecio * GtwDivPrecio)])) + #$FB;
  sDataBlock := #$FF + DLChar(sDataBlock) + sDataBlock;
  sDataBlock := sDataBlock + LrcCheckChar(sDataBlock) + #$F0;
  result := (TransmiteComando($20, xNPos, sDataBlock));
end;

function TSQLGReader.TransmiteComando(iComando, xNPos: integer; sDataBlock: string): boolean;
var iMaxIntentos, iNoIntento, i , xpos: integer;
    chComando : char;
    sw2,
    bOk : boolean;
begin
  try
    try
      Timer1.Enabled:=False;
      xpos:=xNPos;
      sw2:=false;
      if ( iComando in [$10,$30,$F0] ) then begin
         bOk:= true;
         iMaxIntentos:= 0;
      end
      else begin
        bOk:= false;
        if ( iComando in [$00,$20] ) then begin
          iMaxIntentos:= 1;
          iBytesEsperados:= 1;
          if ( iComando in [$20] ) then begin
            sw2:=true;
            Transmitiendo:=True;
          end;
        end
        else begin
          if ( iComando in [$40,$50] ) then
            iMaxIntentos:= MaxIntentosLRC
          else
            iMaxIntentos:= 1;
          if TPosCarga[xpos].DigitosGilbarco=6 then begin
            if ( iComando=$40 ) then
               iBytesEsperados:= 33
            else if ( iComando=$50 ) then
               iBytesEsperados:= 184
            else if ( iComando=$60 ) then
               iBytesEsperados:= 6;
          end
          else begin
            if ( iComando=$40 ) then
               iBytesEsperados:= 39
            else if ( iComando=$50 ) then
               iBytesEsperados:= 256
            else if ( iComando=$60 ) then
               iBytesEsperados:= 8;
          end;
        end;
      end;
      if ( xNPos=16 ) then xNPos:= 0;
      chComando:= char(iComando + xNPos);
      iNoIntento:= 0;
      repeat
        inc(iNoIntento);
        bListo:= false;
        bEndOfText:= false;
        bLineFeed:= false;
        sRespuesta:= '';
        pSerial.FlushInBuffer;
        pSerial.FlushOutBuffer;
        AgregaLog('E '+chComando+' - '+IntToHex(iComando,1)+'.'+IntToStr(xNPos));
        newtimer(etTimeOut,MSecs2Ticks(Trunc(GtwTimeout/IfThen(iComando=$20,3,1))));
        pSerial.PutChar(chComando);
        repeat
           pSerial.ProcessCommunications;
        until ( ( pSerial.OutBuffUsed=0 ) or ( timerexpired(etTimeOut) ) );

        if bOk then
          AgregaLog('sRespuesta1 Length: '+IntToStr(length(sRespuesta)));

        if ( not bOk ) then begin
          if sw2 then
            newtimer(etTimeOut,MSecs2Ticks(Trunc(GtwTimeout/IfThen(iComando=$20,3,1))))
          else
            newtimer(etTimeOut,MSecs2Ticks(Trunc(GtwTimeout/IfThen(iComando=$20,3,1))));
          repeat
             Sleep(5);
             ServiceThread.ProcessRequests(False);
          until ( ( bListo ) or ( timerexpired(etTimeOut) ) or ( not pSerial.Open ) );
          AgregaLog('sRespuesta1 Length: '+IntToStr(length(sRespuesta)));
          if ( bListo ) then begin
            ls:=length(sRespuesta);
            if TPosCarga[xpos].DigitosGilbarco=6 then begin
              if ( iComando=$00 ) then
                 bOk:= ( ( LoNibbleChar(sRespuesta[1])=xNPos ) and ( HiNibbleChar(sRespuesta[1])<>$0 ) )
              else if ( iComando=$20 ) then begin
                 bOk:= ( ( LoNibbleChar(sRespuesta[1])=xNPos ) and ( HiNibbleChar(sRespuesta[1])=$D ) );
              end
              else if ( iComando=$40 ) then begin
                bOk:= ( length(sRespuesta)>31 ) and ValidaFinDataBlock(sRespuesta) and ValidaLRC(sRespuesta);
                if not bOk then
                  AgregaLog('LRC/ETX invalido en respuesta $40 (6 dig): posible bit-flip en puerto serial');
              end
              else if ( iComando=$50 ) then begin
                bOk:= ( ( ( length(sRespuesta) - 4) mod 30)=0 ) and ValidaFinDataBlock(sRespuesta) and ValidaLRC(sRespuesta);
                if not bOk then
                  AgregaLog('LRC/ETX invalido en respuesta $50 (6 dig): posible bit-flip en puerto serial');
              end
              else if ( iComando=$60 ) then begin
                 bOk:= ( length(sRespuesta)=6 );
              end
              else
                 bOk:= false;
            end
            else begin
              if ( iComando=$00 ) then
                 bOk:= ( ( LoNibbleChar(sRespuesta[1])=xNPos ) and ( HiNibbleChar(sRespuesta[1])<>$0 ) )
              else if ( iComando=$20 ) then begin
                 bOk:= ( ( LoNibbleChar(sRespuesta[1])=xNPos ) and ( HiNibbleChar(sRespuesta[1])=$D ) );
              end
              else if ( iComando=$40 ) then begin
                bOk:= ( length(sRespuesta)>37 ) and ValidaFinDataBlock(sRespuesta) and ValidaLRC(sRespuesta);
                if not bOk then
                  AgregaLog('LRC/ETX invalido en respuesta $40 (8 dig): posible bit-flip en puerto serial');
              end
              else if ( iComando=$50 ) then begin
                bOk:= ( ( ( length(sRespuesta) - 4) mod 42)=0 ) and ValidaFinDataBlock(sRespuesta) and ValidaLRC(sRespuesta);
                if not bOk then
                  AgregaLog('LRC/ETX invalido en respuesta $50 (8 dig): posible bit-flip en puerto serial');
              end
              else if ( iComando=$60 ) then begin
                bOk:= ( length(sRespuesta)=8 );
              end
              else
                 bOk:= false;
            end;
          end;
          if ( not bOk ) then begin
            if  ( iNoIntento<iMaxIntentos ) then sleep(GtwTiempoCmnd);
          end
          else if ( iComando=$20 ) and ( not pSerial.Open ) then
            bOk:= false
          else if ( iComando=$20 ) then begin
            sleep(10);
            bListo:= false;
            bEndOfText:= false;
            bLineFeed:= false;
            sRespuesta:= '';
            pSerial.FlushInBuffer;
            pSerial.FlushOutBuffer;
            AgregaLog('sDataBlock: '+sDataBlock);
            for i:= 1 to length ( sDataBlock ) do begin
               newtimer(etTimeOut,MSecs2Ticks(Trunc(GtwTimeout/IfThen(iComando=$20,3,1))));
               pSerial.PutChar(sDataBlock[i]);
               repeat
                  pSerial.ProcessCommunications;
               until (( pSerial.OutBuffUsed=0 ) or ( timerexpired(etTimeOut)));
            end;
            sleep(GtwTiempoCmnd);
            chComando:= char($00 + xNPos);
            AgregaLog('E '+chComando+' - '+IntToHex($00,1)+'.'+IntToStr(xNPos));
            newtimer(etTimeOut,MSecs2Ticks(Trunc(GtwTimeout/IfThen(iComando=$20,3,1))));
            pSerial.PutChar(chComando);
            repeat
               pSerial.ProcessCommunications;
            until (( pSerial.OutBuffUsed=0 ) or ( timerexpired(etTimeOut)));
            newtimer(etTimeOut,MSecs2Ticks(Trunc(GtwTimeout/IfThen(iComando=$20,3,1))));
            repeat
               Sleep(5);
               ServiceThread.ProcessRequests(False);
            until ( ( bListo ) or ( timerexpired(etTimeOut) ) or ( not pSerial.Open ) );        // FALLA
            Transmitiendo:=False;
            AgregaLog('sRespuesta2 Length: '+IntToStr(length(sRespuesta)));
            if length(sRespuesta)>0 then
              bOk:= ( LoNibbleChar(sRespuesta[1])=xNPos )
            else
              bOk:=False;
          end;
        end;
      until ( ( bOk ) or ( iNoIntento>=iMaxIntentos ) or ( not pSerial.Open ) );
      result:= bOk;
    except
      on e:Exception do begin
        AgregaLog('Error TransmiteComando: '+e.Message);
        // Solo se reabre el puerto si el proceso sigue corriendo
        if estado>0 then begin
          pSerial.Open:=False;
          Sleep(200);
          pSerial.Open:=True;
        end;
        GuardarLog(0);
      end;
    end;
  finally
    Transmitiendo:=False;
    // HALT o INITIALIZE pueden llegar mientras se espera respuesta
    Timer1.Enabled:=estado>0;
  end;
end;

function TSQLGReader.DataControlWordValue(chDataControlWord: char; iLongitud: integer): longint;
var
  xValor: longint;
  iPosicion: integer;
begin
  iPosicion := pos(chDataControlWord, sRespuesta);
  if ((iPosicion = 0) or ((iPosicion + 1 + iLongitud) > length(sRespuesta))) then
    xValor := 0
  else
    xValor := BcdToInt(copy(sRespuesta, iPosicion + 1, iLongitud));
  result := xValor;
end;

function TSQLGReader.ValidaLRC(const sDatos: string): boolean;
var
  iSumaNibbles, iNibbleCalculado, iNibbleRecibido, i: integer;
begin
  result := false;
  if length(sDatos) < 3 then
    Exit;

  iSumaNibbles := 0;
  for i := 1 to length(sDatos) - 2 do
    iSumaNibbles := iSumaNibbles + (ord(sDatos[i]) and $0F);

  iNibbleCalculado := ((iSumaNibbles xor $0F) + 1) and $0F;
  iNibbleRecibido := ord(sDatos[length(sDatos) - 1]) and $0F;

  result := (iNibbleCalculado = iNibbleRecibido);
end;

function TSQLGReader.ValidaFinDataBlock(const sDatos: string): boolean;
begin
  result := (length(sDatos) > 0) and (sDatos[length(sDatos)] = #$F0);
end;

function TSQLGReader.DameTotales6(xNPos: integer; var rTotalizadorLitros1, rTotalizadorPesos1, rTotalizadorLitros2, rTotalizadorPesos2, rTotalizadorLitros3, rTotalizadorPesos3: real): boolean;
var
  xNMang: integer;
  bOk: boolean;
begin
  rTotalizadorLitros1 := 0;
  rTotalizadorPesos1 := 0;
  rTotalizadorLitros2 := 0;
  rTotalizadorPesos2 := 0;
  rTotalizadorLitros3 := 0;
  rTotalizadorPesos3 := 0;
  bOk := ((TransmiteComando($50, xNPos, '')) and (length(sRespuesta) >= 34));
  AgregaLog(IfThen(bOk, 'Totales correctos', 'Totales incorrectos'));
  if (bOk) then
  begin
    delete(sRespuesta, 1, 1);
    while (length(sRespuesta) > 30) do
    begin
      xNMang := (LoNibbleChar(sRespuesta[2])) + 1;
      AgregaLog('MangTot: ' + IntToStr(xNMang));
      case (xNMang) of
        1:
          begin
            rTotalizadorLitros1 := DataControlWordValue(#$F9, 8) / GtwDivTotLts;
            if rTotalizadorLitros1 = 0 then
              rTotalizadorLitros1 := 0.01;
            rTotalizadorPesos1 := DataControlWordValue(#$FA, 8) / GtwDivTotImporte;
            AgregaLog('TotLts1: ' + FloatToStr(rTotalizadorLitros1));
            AgregaLog('TotImp1: ' + FloatToStr(rTotalizadorPesos1));
          end;
        2:
          begin
            rTotalizadorLitros2 := DataControlWordValue(#$F9, 8) / GtwDivTotLts;
            if rTotalizadorLitros2 = 0 then
              rTotalizadorLitros2 := 0.01;
            rTotalizadorPesos2 := DataControlWordValue(#$FA, 8) / GtwDivTotImporte;
            AgregaLog('TotLts2: ' + FloatToStr(rTotalizadorLitros2));
            AgregaLog('TotImp2: ' + FloatToStr(rTotalizadorPesos2));
          end;
        3:
          begin
            rTotalizadorLitros3 := DataControlWordValue(#$F9, 8) / GtwDivTotLts;
            if rTotalizadorLitros3 = 0 then
              rTotalizadorLitros3 := 0.01;
            rTotalizadorPesos3 := DataControlWordValue(#$FA, 8) / GtwDivTotImporte;
            AgregaLog('TotLts3: ' + FloatToStr(rTotalizadorLitros3));
            AgregaLog('TotImp3: ' + FloatToStr(rTotalizadorPesos3));
          end;
      end;
      delete(sRespuesta, 1, 30);
    end;
  end;
  result := bOk;
end;

function TSQLGReader.DameTotales8(xNPos: integer; var rTotalizadorLitros1, rTotalizadorPesos1, rTotalizadorLitros2, rTotalizadorPesos2, rTotalizadorLitros3, rTotalizadorPesos3: real): boolean;
var
  xNMang: integer;
  bOk: boolean;
begin
  rTotalizadorLitros1 := 0;
  rTotalizadorPesos1 := 0;
  rTotalizadorLitros2 := 0;
  rTotalizadorPesos2 := 0;
  rTotalizadorLitros3 := 0;
  rTotalizadorPesos3 := 0;
  bOk := ((TransmiteComando($50, xNPos, '')) and (length(sRespuesta) >= 46));
  if (bOk) then
  begin
    delete(sRespuesta, 1, 1);
    while (length(sRespuesta) > 30) do
    begin
      xNMang := (LoNibbleChar(sRespuesta[2])) + 1;
      case (xNMang) of
        1:
          begin
            rTotalizadorLitros1 := DataControlWordValue(#$F9, 12) / GtwDivTotLts;
            rTotalizadorPesos1 := DataControlWordValue(#$FA, 12) / GtwDivTotImporte;
          end;
        2:
          begin
            rTotalizadorLitros2 := DataControlWordValue(#$F9, 12) / GtwDivTotLts;
            rTotalizadorPesos2 := DataControlWordValue(#$FA, 12) / GtwDivTotImporte;
          end;
        3:
          begin
            rTotalizadorLitros3 := DataControlWordValue(#$F9, 12) / GtwDivTotLts;
            rTotalizadorPesos3 := DataControlWordValue(#$FA, 12) / GtwDivTotImporte;
          end;
      end;
      delete(sRespuesta, 1, 42);
    end;
  end;
  result := bOk;
end;

function TSQLGReader.DameLecturas6(xNPos: integer; var xNMang: integer; var rLitros, rPrecio, rPesos: real): boolean;
var
  bOk: boolean;
begin
  try
    bOk := ((TransmiteComando($40, xNPos, '')) and (length(sRespuesta) >= 33));
    if bOk then
      AgregaLog('Lecturas correctas');
    if (bOk) then
    begin
      xNMang := DataControlWordValue(#$F6, 1) + 1;
      AgregaLog('Manguera recibida: ' + IntToStr(xNMang));
      rPrecio := DataControlWordValue(#$F7, 4);
      rLitros := DataControlWordValue(#$F9, 6);
      rPesos := DataControlWordValue(#$FA, 6);
      rPrecio := rPrecio / GtwDivPrecio;
      rLitros := rLitros / TPosCarga[PosCiclo].DivLitros;
      rPesos := rPesos / TPosCarga[PosCiclo].DivImporte;
    end;
    result := bOk;
  except
    on e: Exception do
      AgregaLog('Error DameLecturas6:' + e.Message);
  end;
end;

function TSQLGReader.DameLecturas8(xNPos: integer; var xNMang: integer; var rLitros, rPrecio, rPesos: real): boolean;
var
  bOk: boolean;
begin
  bOk := ((TransmiteComando($40, xNPos, '')) and (length(sRespuesta) >= 39));
  if (bOk) then
  begin
    xNMang := DataControlWordValue(#$F6, 1) + 1;
    rPrecio := DataControlWordValue(#$F7, 6);
    rLitros := DataControlWordValue(#$F9, 8);
    rPesos := DataControlWordValue(#$FA, 8);
    rPrecio := rPrecio / GtwDivPrecio;
    rLitros := rLitros / TPosCarga[PosCiclo].DivLitros;
    rPesos := rPesos / TPosCarga[PosCiclo].DivImporte;
  end;
  result := bOk;
end;

function TSQLGReader.DameVentaProceso6(xNPos: integer; var rPesos: real): boolean;
var
  bOk: boolean;
begin
  bOk := ((TransmiteComando($60, xNPos, '')) and (length(sRespuesta) >= 6));
  if (bOk) then
    rPesos := BcdToInt(copy(sRespuesta, 1, 6)) / TPosCarga[PosCiclo].DivImporte;
  result := bOk;
end;

function TSQLGReader.DameVentaProceso8(xNPos: integer; var rPesos: real): boolean;
var
  bOk: boolean;
begin
  bOk := ((TransmiteComando($60, xNPos, '')) and (length(sRespuesta) >= 8));
  if (bOk) then
    rPesos := BcdToInt(copy(sRespuesta, 1, 8)) / TPosCarga[PosCiclo].DivImporte;
  result := bOk;
end;

function TSQLGReader.EnviaPresetBomba6(xNPos, xNMang, xNPrec: integer; rPesos, rLitros: real): boolean;
var
  sGrade, sPriceLevel, sPresetType, sAmount, sDataBlock: string;
begin
  AgregaLog('EnviaPresetBomba6 Pos: '+IntToStr(xNPos));
  if (xNMang = 0) then
    sGrade := ''
  else
    sGrade := #$F6 + char($E0 + xNMang - 1);
  if (xNPrec = 1) then
    sPriceLevel := #$F4
  else
    sPriceLevel := #$F5;
  if (rLitros > 0) then
  begin
    sPresetType := #$F1;
    sAmount := format('%5.5d', [round(rLitros * GtwDivPresetLts)]);
  end
  else
  begin
    sPresetType := #$F2;
    sAmount := format('%6.6d', [round(rPesos * GtwDivPresetPesos)]);
  end;
  sDataBlock := sPresetType + sPriceLevel + sGrade + #$F8 + BcdToStr(sAmount) + #$FB;
  sDataBlock := #$FF + DLChar(sDataBlock) + sDataBlock;
  sDataBlock := sDataBlock + LrcCheckChar(sDataBlock) + #$F0;
  result := (TransmiteComando($20, xNPos, sDataBlock));
end;

function TSQLGReader.EnviaPresetBomba8(xNPos, xNMang, xNPrec: integer; rPesos, rLitros: real): boolean;
var
  sGrade, sPriceLevel, sPresetType, sAmount, sDataBlock: string;
begin
  AgregaLog('EnviaPresetBomba8 Pos: '+IntToStr(xNPos));
  if (xNMang = 0) then
    sGrade := ''
  else
    sGrade := #$F6 + char($E0 + xNMang - 1);
  if (xNPrec = 1) then
    sPriceLevel := #$F4
  else
    sPriceLevel := #$F5;
  if (rLitros > 0) then
  begin
    sPresetType := #$F1;
    sAmount := format('%8.8d', [round(rLitros * GtwDivPresetLts)]);
  end
  else
  begin
    sPresetType := #$F2;
    sAmount := format('%8.8d', [round(rPesos * GtwDivPresetPesos)]);
  end;
  sDataBlock := sPresetType + sPriceLevel + sGrade + #$F8 + BcdToStr(sAmount) + #$FB;
  sDataBlock := #$FF + DLChar(sDataBlock) + sDataBlock;
  sDataBlock := sDataBlock + LrcCheckChar(sDataBlock) + #$F0;
  result := (TransmiteComando($20, xNPos, sDataBlock));
end;

function TSQLGReader.TransmiteComandoEsp(sDataBlock: string): boolean;
var
  i: integer;
begin
  Result := False;
  try
    Timer1.Enabled:=False;
    try
      sleep(10);
      bListo:=False;
      pSerial.FlushInBuffer;
      pSerial.FlushOutBuffer;
      AgregaLog('E xEsp '+sDataBlock);
      for i := 1 to length(sDataBlock) do
      begin
        pSerial.PutChar(sDataBlock[i]);
        repeat
          pSerial.ProcessCommunications;
        until (pSerial.OutBuffUsed = 0);
      end;
      AgregaLog('Mando xEsp');
      sleep(GtwTiempoCmnd);
      newtimer(etTimeOut, MSecs2Ticks(GtwTimeout));
      repeat
        Sleep(5);
        ServiceThread.ProcessRequests(False);
      until ((bListo) or (timerexpired(etTimeOut)) or (not pSerial.Open));        // FALLA
      AgregaLog('sRespuesta1 xEsp: '+IfThen(bListo,'exitoso','fallido'));
      Result := bListo;
    except
      on e:Exception do begin
        AgregaLog('Error TransmiteComandoEsp: '+e.Message);
        GuardarLog(0);
        Result := False;
      end;
    end;
  finally
    // HALT o INITIALIZE pueden llegar mientras se espera respuesta
    Timer1.Enabled:=estado>0;
  end;
end;

function TSQLGReader.AgregaPosCarga(posiciones: TlkJSONbase): string;
var
  i, j, k, xisla, xpos, xcomb, xnum, xc: integer;
  dataPos: string;
  existe: boolean;
  mangueras: TlkJSONbase;
  cPos, cMang: string;
  posArr  : TlkJSONlist;
  posObj      : TlkJSONObject;
  hosesArr    : TlkJSONlist;
  hoseObj     : TlkJSONObject;
begin
  try
    if not detenido then
    begin
      Result := 'False|Es necesario detener el proceso antes de inicializar las posiciones de carga|';
      Exit;
    end;

    MaxPosCarga := 0;
    xc:=0;
    for i := 1 to 32 do
      with TPosCarga[i] do
      begin
        xCiclo:=xc;
        inc(xc);
        if xc>2 then
          xc:=0;
        DigitosGilbarco := 6;
        StFluPos:=0;
        FluAct:=false;
        FluActMang:=0;
        HoraPresetFluAct:=0;
        swflujovehiculo:=false;
        flujovehiculo:=0;
        PasoPresetVehiculo:=pvLibre;
        MangPresetVehiculo:=0;
        PesosPresetVehiculo:=0;
        LitrosPresetVehiculo:=0;
        HoraPresetVehiculo:=0;
        ValorFlujoOriginal:=0;
        for j := 1 to 3 do begin
          TAdicf[i, j] := 0;
          FluActPendiente[j] := False;
          FluActConfigurado[j] := False;
          HoraReaplicaFluAct[j] := 0;
        end;
        DivImporte := GtwDivImporte;
        DivLitros := GtwDivLitros;
        estatus := 0;
        estatusant := 0;
        FallosEstat := 0;
        SinComunicacion := false;
        HoraDesconexion := 0;
        SwRevisaAutorizadoRun := false;
        HoraOcc:=0;
        NoComb := 0;
        SwPreset := false;
        importe := 0;
        volumen := 0;
        precio := 0;
        tipopago := 0;
        Esperafinventa := 0;
        SwCargando := false;
        for j := 1 to MCxP do
        begin
          TotalLitros[j] := 0;
          TCambioPrecN1[j] := false;
          TCambioPrecN2[j] := false;
          TNuevoPrec[j] := 0;
        end;
        SwDeshabil := false;
        SwTotales := true;
        SwTotalesLeidos := false;
        SwLeeVenta := False;
        SwFinVenta := false;
        SwNivelPrecio := true;
        SwCambiaPrecio := false;
        SwPreset := false;
        Fallosestat := 0;
        HoraNivelPrecio := Now;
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

    for i := 0 to posiciones.Count - 1 do
    begin
      xpos := posiciones.Child[i].Field['DispenserId'].Value;
      if xpos > MaxPosCarga then
        MaxPosCarga := xpos;
      with TPosCarga[xpos] do
      begin
        SwPrec := false;
        existe := false;

        if PermiteModoNormal then begin
          if posiciones.Child[i].Field['OperationMode'].Value='FULLSERVICE' then
            ModoOpera:='Normal'
          else
            ModoOpera:='Prepago';
        end
        else
          ModoOpera:='Prepago';

        DigitosGilbarco:=StrToIntDef(ExtraeElemStrSep(DigGilbarco,xpos,';'),6);

        DivImporte:=IfThen(DigitosGilbarco=8,1000,100);
        DivLitros:=IfThen(DigitosGilbarco=8,1000,100);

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

        mangueras := posiciones.Child[i].Field['Hoses'];
        for j := 0 to mangueras.Count - 1 do
        begin
          xcomb := mangueras.Child[j].Field['ProductId'].Value;
          for k := 1 to NoComb do
            if TComb[k] = xcomb then
              existe := true;

          if not existe then
          begin
            inc(NoComb);
            TComb[NoComb] := xcomb;
            TMang[NoComb] := mangueras.Child[j].Field['HoseId'].Value;
            EsDiesel:=(NoComb=1) and (xcomb>1);
            if TMang[NoComb] > 0 then
            begin
              TPosx[NoComb] := TMang[NoComb];
              DespliegaMemo4('>>NoComb ' + inttostr(NoComb) + '    Comb ' + inttostr(xcomb) + '    xPos ' + inttostr(TPosx[NoComb]));
            end
            else if NoComb <= 2 then
              TPosx[NoComb] := NoComb
            else
              TPosx[NoComb] := 1;

            hoseObj := TlkJSONObject.Create;
            hoseObj.Add('HoseId',TMang[NoComb]);
            hoseObj.Add('ProductId', xcomb);
            hoseObj.Add('Total', 0);
            hosesArr.Add(hoseObj);
          end;
        end;
        posObj.Add('Hoses', hosesArr);
      end;
      posArr.Add(posObj);
    end;
    CargaFlujoAct;
  except
    on e: Exception do
      Result := 'False|Excepcion: ' + e.Message + '|';
  end;
end;

function TSQLGReader.IniciaPSerial(datosPuerto: string): string;
var
  puerto: string;
begin
  try
    if pSerial.Open then
    begin
      Result := 'False|El puerto ya se encontraba abierto|';
      Exit;
    end;

    puerto := ExtraeElemStrSep(datosPuerto, 2, ',');
    if Length(puerto) >= 4 then
    begin
      if StrToIntDef(Copy(puerto, 4, Length(puerto) - 3), -99) = -99 then
      begin
        Result := 'False|Favor de indicar un numero de puerto correcto|';
        Exit;
      end
      else
        pSerial.ComNumber := StrToInt(Copy(puerto, 4, Length(puerto) - 3));
    end
    else
    begin
      if StrToIntDef(ExtraeElemStrSep(datosPuerto, 2, ','), -99) = -99 then
      begin
        Result := 'False|Favor de indicar un numero de puerto correcto|';
        Exit;
      end
      else
        pSerial.ComNumber := StrToInt(ExtraeElemStrSep(datosPuerto, 2, ','));
    end;

    if StrToIntDef(ExtraeElemStrSep(datosPuerto, 3, ','), -99) = -99 then
    begin
      Result := 'False|Favor de indicar los baudios correctos|';
      Exit;
    end
    else
      pSerial.Baud := StrToInt(ExtraeElemStrSep(datosPuerto, 3, ','));

    if ExtraeElemStrSep(datosPuerto, 4, ',') <> '' then
    begin
      case ExtraeElemStrSep(datosPuerto, 4, ',')[1] of
        'N':
          pSerial.Parity := pNone;
        'E':
          pSerial.Parity := pEven;
        'O':
          pSerial.Parity := pOdd;
      else
        begin
          Result := 'False|Favor de indicar una paridad correcta [N,E,O]|';
          Exit;
        end;
      end;
    end
    else
    begin
      Result := 'False|Favor de indicar una paridad [N,E,O]|';
      Exit;
    end;

    if StrToIntDef(ExtraeElemStrSep(datosPuerto, 5, ','), -99) = -99 then
    begin
      Result := 'False|Favor de indicar los bits de datos correctos|';
      Exit;
    end
    else
      pSerial.DataBits := StrToInt(ExtraeElemStrSep(datosPuerto, 5, ','));

    if StrToIntDef(ExtraeElemStrSep(datosPuerto, 6, ','), -99) = -99 then
    begin
      Result := 'False|Favor de indicar los bits de paro correctos|';
      Exit;
    end
    else
      pSerial.StopBits := StrToInt(ExtraeElemStrSep(datosPuerto, 6, ','));

    pSerial.TraceAllHex := true;
    pSerial.TraceName := 'c:\OGTrace.txt';
    pSerial.Tracing := tlOn;
  except
    on e: Exception do
      Result := 'False|Excepcion: ' + e.Message + '|';
  end;
end;

function TSQLGReader.NoElemStrEnter(xstr: string): word;
var
  i, cont, nc: word;
begin
  xstr := xstr + ' ';
  cont := 1;
  i := 1;
  nc := length(xstr);
  while (i < nc) do
  begin
    if (xstr[i] = #13) and (xstr[i + 1] = #10) then
    begin
      inc(i);
      inc(cont);
    end;
    inc(i);
  end;
  result := cont;
end;

function TSQLGReader.ExtraeElemStrEnter(xstr: string; ind: word): string;
var
  i, cont, nc: word;
  ss: string;
begin
  xstr := xstr + ' ';
  cont := 1;
  ss := '';
  i := 1;
  nc := length(xstr);
  while (cont < ind) and (i < nc) do
  begin
    if (xstr[i] = #13) and (xstr[i + 1] = #10) then
    begin
      inc(i);
      inc(cont);
    end;
    inc(i);
  end;
  while (i < nc) do
  begin
    if (xstr[i] = #13) and (xstr[i + 1] = #10) then
      i := nc
    else
      ss := ss + xstr[i];
    inc(i);
  end;
  result := limpiastr(ss);
end;

procedure TSQLGReader.ProcesaComandos;
var
  ss, rsp, ss2, precios: string;
  xcmnd, xpos, xcomb, i, xc, xp, xfolio: integer;
  ximporte, xlitros: real;
  precioComb: Double;
  SnImporteStr, decImporteStr, flujoStr: string;

begin
  try
    CmndNuevo:=False;
    if (minutosLog > 0) and (MinutesBetween(Now, horaLog) >= minutosLog) then
    begin
      horaLog := Now;
      GuardarLog(0);
    end;
    // Checa Comandos
    for xcmnd := 1 to 200 do
    begin
      if (TabCmnd[xcmnd].SwActivo) and (not TabCmnd[xcmnd].SwResp) then
      begin
        SwAplicaCmnd := true;
        ss := ExtraeElemStrSep(TabCmnd[xcmnd].comando, 1, ' ');
        AgregaLog(TabCmnd[xcmnd].comando);
        // CMND: FLU ON
        if ss='FLUSTD' then begin
          if (StFlu>0) and (TipoClb<>'2') then
            rsp:='Comandos Flu en proceso'
          else begin
            rsp:='OK';

            case TipoClb[1] of
             '2':begin  // Por posicion de carga
                   for xpos:=1 to MaxPosCarga do
                     TPosCarga[xpos].StFluPos:=1;
                 end;
             '8':begin  // Porcentajes de ConfAdic con presets 9,BB,M,P,%
                   FluMin8:=False;
                   Recalcula8:=True;
                 end;
            else begin  // General
                   StFlu:=1;
                 end;
            end;
          end;
        end
//        // CMND: FLU OFF
        else if (ss='FLUMIN') and (TipoClb[1]='8') then begin
          // Responde hasta que se aplican los presets de 0%
          SwAplicaCmnd:=False;
          if TabCmnd[xcmnd].SwNuevo then begin
            FluMin8:=True;
            Recalcula8:=True;
          end
          else if not Cola8Ocupada then begin
            rsp:='OK';
            GuardarLog(0);
            SwAplicaCmnd:=True;
          end;
        end
        else if ss='FLUMIN' then begin
          SwAplicaCmnd:=False;
          if TabCmnd[xcmnd].SwNuevo then begin
            if (StFlu>0) and (TipoClb<>'2') then begin
              rsp:='Comandos Flu en proceso';
              SwAplicaCmnd:=True;
            end
            else begin
              if TipoClb='1' then begin
                SwAplicaCmnd:=True;
                rsp:='OK';
              end;
              SwEspMinimoCerrar:=True;
              StFlu:=11;
              for xpos:=1 to MaxPosCarga do
                TPosCarga[xPos].StFluPos:=11;
            end;
          end
          else if (not SwEspMinimoCerrar) and (((StFlu=0) and (TipoClb<>'2')) or (TipoClb='2')) then begin
            rsp:='OK';
            GuardarLog(0);
            SwAplicaCmnd:=True;
          end;
        end
//        // CMND: FLU $     Especial para tipoclb=2
        else if ss='FLU$' then begin
          rsp:='OK';
          ss:=TabCmnd[xcmnd].Comando;
          delete(ss,1,5);
          AgregaLog(ss);
          ss2:=HexSepToStr(ss);
          TransmiteComandoEsp(ss2);
          SwEspMinimoCerrar:=False;
        end
        else if ss='FLUACT' then begin
          rsp:='OK';
          if TipoClb[1]='8' then
            Recalcula8:=True
          else
            for xpos:=1 to MaxPosCarga do
              TPosCarga[xpos].FluAct:=True;
        end
        // CMND: PROGRAMA PROTECCIONES (PROT 1;10;20)
        else if ss='PROT' then begin
          if TipoClb[1]<>'8' then
            rsp:='Protecciones Gilbarco solo disponibles para TipoClb=8'
          else begin
            ProtGilbarco:=CodigoProteccion8(ExtraeElemStrSep(TabCmnd[xcmnd].Comando,2,' '));
            with TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'PDISPENSARIOS.ini') do
            try
              WriteString('CONF', 'ProtGilbarco', IntToStr(ProtGilbarco));
            finally
              Free;
            end;
            Recalcula8:=True;
            rsp:='OK';
            AgregaLog('Proteccion Gilbarco registrada: '+IntToStr(ProtGilbarco));
          end;
        end
        else if ss='ESTADI' then begin
          if (StFlu=0) and ((TipoClb[1]<>'8') or (not Cola8Ocupada)) then begin
            rsp:='OK';
            if SwEspMinimoCerrar then begin
              GuardarLog(0);
              SwEspMinimoCerrar:=False;
            end;
          end
          else
            rsp:='Comandos en proceso';
        end
        // ORDENA CARGA DE COMBUSTIBLE
        else if ss = 'OCC' then
        begin
          xpos := StrToIntDef(ExtraeElemStrSep(TabCmnd[xcmnd].comando, 2, ' '), 0);
          rsp := 'OK';
          if (xpos in [1..MaxPosCarga]) then
          begin
            if (TPosCarga[xpos].estatus in [1, 5]) and
               (TPosCarga[xpos].PasoPresetVehiculo = pvLibre) and
               (TPosCarga[xpos].FluActMang = 0) and (not TPosCarga[xpos].FluAct) then
            begin
              try
                TPosCarga[xpos].swflujovehiculo := false;
                TPosCarga[xpos].flujovehiculo := 0;
                SnImporteStr := ExtraeElemStrSep(TabCmnd[xcmnd].comando, 3, ' ');
                // Flujo por Vehiculo (igual que PAM): si el importe trae 5 decimales
                // en vez de 2 y esta habilitado por configuracion, el 3er decimal es
                // el digito de vehiculo (0-9); el valor especial '1.23' en los ultimos
                // 3 decimales equivale a "sin vehiculo" (digito 0). Los 3 digitos
                // extra se recortan para recuperar el importe real de la venta.
                decImporteStr := ExtraeElemStrSep(SnImporteStr, 2, '.');
                if (Length(decImporteStr) = 5) and (FlujoPorVehiculo) then
                begin
                  TPosCarga[xpos].swflujovehiculo := true;
                  flujoStr := decImporteStr[3] + '.' + copy(decImporteStr, 4, 2);
                  if flujoStr = '1.23' then
                    TPosCarga[xpos].flujovehiculo := 0
                  else
                    TPosCarga[xpos].flujovehiculo := StrToInt(decImporteStr[3]);
                  ximporte := StrToFloat(copy(SnImporteStr, 1, Length(SnImporteStr) - 3));
                end
                else
                  ximporte := StrToFLoat(SnImporteStr);
                xlitros := 0;
                if TPosCarga[xpos].DigitosGilbarco = 8 then
                  rsp := ValidaCifra(ximporte, 6, 2)
                else
                  rsp := ValidaCifra(ximporte, 4, 2);
                if rsp = 'OK' then
                  if (ximporte < 0.50) then
                    ximporte := 0;
                TPosCarga[xpos].MontoPreset := '$ ' + FormatoMoneda(ximporte);
              except
                rsp := 'Error en Importe';
              end;
              if rsp = 'OK' then
              begin
                TPosCarga[xpos].tipopago := StrToIntDef(ExtraeElemStrSep(TabCmnd[xcmnd].comando, 5, ' '), 0);
                if rsp = 'OK' then
                begin
                  if (TPosCarga[xpos].estatus in [1, 5, 9]) then
                  begin
                    ss := ExtraeElemStrSep(TabCmnd[xcmnd].comando, 4, ' ');
                    xcomb := StrToIntDef(ss, 0);
                    xp := PosicionDeCombustible(xpos, xcomb);
                    TPosCarga[xpos].Esperafinventa := StrToIntDef(ExtraeElemStrSep(TabCmnd[xcmnd].comando, 6, ' '), 0);
                    if TPosCarga[xpos].swflujovehiculo then
                      rsp := IniciaPresetVehiculo(xpos, xp, ximporte, 0)
                    else
                    // Preset Pesos
                    if TPosCarga[xpos].DigitosGilbarco = 6 then
                    begin
                      if ximporte > 0 then
                      begin
                        if EnviaPresetBomba6(xpos, xp, 1, ximporte, 0) then
                        begin
                          if Autoriza(xpos) then
                          begin
                            AgregaLog('Se autorizo preset Pos: '+IntToStr(xpos));
                            TPosCarga[xpos].SwPreset := true;
                          end
                          else
                            rsp := 'No se pudo autorizar';
                        end
                        else
                          rsp := 'No se pudo prefijar';
                      end
                      else
                      begin
                        if Autoriza(xpos) then
                        begin
                          AgregaLog('Se autorizo preset Pos: '+IntToStr(xpos));
                          TPosCarga[xpos].SwPreset := true;
                        end
                        else
                          rsp := 'No se pudo autorizar';
                      end;
                    end
                    else
                    begin
                      if ximporte > 0 then
                      begin
                        if EnviaPresetBomba8(xpos, xp, 1, ximporte, 0) then
                        begin
                          if Autoriza(xpos) then
                          begin
                            AgregaLog('Se autorizo preset Pos: '+IntToStr(xpos));
                            TPosCarga[xpos].SwPreset := true;
                          end
                          else
                            rsp := 'No se pudo autorizar';
                        end
                        else
                          rsp := 'No se pudo prefijar';
                      end
                      else
                      begin
                        if Autoriza(xpos) then
                        begin
                          AgregaLog('Se autorizo preset Pos: '+IntToStr(xpos));
                          TPosCarga[xpos].SwPreset := true;
                        end
                        else
                          rsp := 'No se pudo autorizar';
                      end;
                    end;
                    // Fin
                  end
                  else
                    rsp := 'Posicion de Carga no Disponible';
                end;
              end;
            end
            else
            begin
              // Con estatus valido, el preset lo bloquean las banderas de flujo
              if TPosCarga[xpos].estatus in [1, 5] then
                AgregaLog('Preset no enviado Pos: '+IntToStr(xpos)+' - PasoPresetVehiculo='+
                  IntToStr(ord(TPosCarga[xpos].PasoPresetVehiculo))+
                  ' FluActMang='+IntToStr(TPosCarga[xpos].FluActMang)+
                  ' FluAct='+BoolToStr(TPosCarga[xpos].FluAct, True));
              rsp := 'Posicion de Carga no Disponible';
            end;
          end
          else
            rsp := 'Posicion de Carga no Existe';
        end
        else if ss = 'OCL' then
        begin
          xpos := StrToIntDef(ExtraeElemStrSep(TabCmnd[xcmnd].comando, 2, ' '), 0);
          rsp := 'OK';
          if (xpos in [1..MaxPosCarga]) then
          begin
            if (TPosCarga[xpos].estatus in [1, 5]) and
               (TPosCarga[xpos].PasoPresetVehiculo = pvLibre) and
               (TPosCarga[xpos].FluActMang = 0) and (not TPosCarga[xpos].FluAct) then
            begin
              try
                TPosCarga[xpos].swflujovehiculo := false;
                TPosCarga[xpos].flujovehiculo := 0;
                SnImporteStr := ExtraeElemStrSep(TabCmnd[xcmnd].comando, 3, ' ');
                // Flujo por Vehiculo (igual que en OCC): 5 decimales en vez de 2
                // indican que el 3er decimal trae el digito de vehiculo.
                decImporteStr := ExtraeElemStrSep(SnImporteStr, 2, '.');
                if (Length(decImporteStr) = 5) and (FlujoPorVehiculo) then
                begin
                  TPosCarga[xpos].swflujovehiculo := true;
                  flujoStr := decImporteStr[3] + '.' + copy(decImporteStr, 4, 2);
                  if flujoStr = '1.23' then
                    TPosCarga[xpos].flujovehiculo := 0
                  else
                    TPosCarga[xpos].flujovehiculo := StrToInt(decImporteStr[3]);
                  xlitros := StrToFloat(copy(SnImporteStr, 1, Length(SnImporteStr) - 3));
                end
                else
                  xlitros := StrToFLoat(SnImporteStr);
                ximporte := 0;
                rsp := ValidaCifra(xlitros, 3, 2);
                if rsp = 'OK' then
                  if (xlitros < 0.10) then
                    xlitros := 999;
                TPosCarga[xpos].MontoPreset := FormatoMoneda(xlitros) + ' lts';
              except
                rsp := 'Error en Litros';
              end;
              if rsp = 'OK' then
              begin
                TPosCarga[xpos].tipopago := StrToIntDef(ExtraeElemStrSep(TabCmnd[xcmnd].comando, 5, ' '), 0);
                if rsp = 'OK' then
                begin
                  if (TPosCarga[xpos].estatus in [1, 5, 9]) then
                  begin
                    ss := ExtraeElemStrSep(TabCmnd[xcmnd].comando, 4, ' ');
                    xcomb := StrToIntDef(ss, 0);
                    xp := PosicionDeCombustible(xpos, xcomb);
                    TPosCarga[xpos].Esperafinventa := StrToIntDef(ExtraeElemStrSep(TabCmnd[xcmnd].comando, 6, ' '), 0);
                    if TPosCarga[xpos].swflujovehiculo then
                      rsp := IniciaPresetVehiculo(xpos, xp, 0, xlitros)
                    else
                    // Preset Litros
                    if TPosCarga[xpos].DigitosGilbarco = 6 then
                    begin
                      if EnviaPresetBomba6(xpos, xp, 1, 0, xlitros) then
                      begin
                        if Autoriza(xpos) then
                        begin
                          AgregaLog('Se autorizo preset Pos: '+IntToStr(xpos));
                          TPosCarga[xpos].SwPreset := true;
                        end
                        else
                          rsp := 'No se pudo autorizar';
                      end
                      else
                        rsp := 'No se pudo prefijar';
                    end
                    else
                    begin
                      if EnviaPresetBomba8(xpos, xp, 1, 0, xlitros) then
                      begin
                        if Autoriza(xpos) then
                        begin
                          AgregaLog('Se autorizo preset Pos: '+IntToStr(xpos));
                          TPosCarga[xpos].SwPreset := true;
                        end
                        else
                          rsp := 'No se pudo autorizar';
                      end
                      else
                        rsp := 'No se pudo prefijar';
                    end;
                    // Fin
                  end
                  else
                    rsp := 'Posicion de Carga no Disponible';
                end;
              end;
            end
            else
            begin
              // Con estatus valido, el preset lo bloquean las banderas de flujo
              if TPosCarga[xpos].estatus in [1, 5] then
                AgregaLog('Preset no enviado Pos: '+IntToStr(xpos)+' - PasoPresetVehiculo='+
                  IntToStr(ord(TPosCarga[xpos].PasoPresetVehiculo))+
                  ' FluActMang='+IntToStr(TPosCarga[xpos].FluActMang)+
                  ' FluAct='+BoolToStr(TPosCarga[xpos].FluAct, True));
              rsp := 'Posicion de Carga no Disponible';
            end;
          end
          else
            rsp := 'Posicion de Carga no Existe';

        end
        // ORDENA FIN DE VENTA
        else if ss = 'FINV' then
        begin
          xpos := StrToIntDef(ExtraeElemStrSep(TabCmnd[xcmnd].comando, 2, ' '), 0);
          rsp := 'OK';
          if (xpos in [1..MaxPosCarga]) then
          begin
            TPosCarga[xpos].tipopago := StrToIntDef(ExtraeElemStrSep(TabCmnd[xcmnd].comando, 3, ' '), 0);
            if (TPosCarga[xpos].Estatus in [3, 4]) then
            begin // EOT
              if (not TPosCarga[xpos].swcargando) then
                TPosCarga[xpos].esperafinventa := 0
              else
              begin
                if (TPosCarga[xpos].swcargando) and (TPosCarga[xpos].Estatus = 1) then
                begin
                  TPosCarga[xpos].swcargando := false;
                  TPosCarga[xpos].esperafinventa := 0;
                  rsp := 'OK';
                end
                else
                  rsp := 'Posicion no esta despachando';
              end;
            end
            else  // EOT
              rsp := 'Posicion aun no esta en fin de venta';
          end
          else
            rsp := 'Posicion de Carga no Existe';

        end
        // CMND: DESAUTORIZA VENTA DE COMBUSTIBLE
        else if (ss = 'DVC') then
        begin
          rsp := 'OK';
          xpos := strtointdef(ExtraeElemStrSep(TabCmnd[xcmnd].comando, 2, ' '), 0);
          if xpos in [1..MaxPosCarga] then
          begin
            if TPosCarga[xpos].PasoPresetVehiculo <> pvLibre then
            begin
              TPosCarga[xpos].PasoPresetVehiculo := pvCancelacion;
              TPosCarga[xpos].HoraPresetVehiculo := Now;
              if not DetenerDespacho(xpos) then
                rsp := 'No se pudo detener; restauracion de flujo pendiente';
              AgregaLog('Flujo vehiculo cancelado; restauracion pendiente Pos: '+IntToStr(xpos));
            end
            else if (TPosCarga[xpos].estatus in [2, 9]) then
            begin
              if DetenerDespacho(xpos) then
              begin
              end;
            end;
          end;
        end
        else if (ss = 'REANUDAR') then
        begin
          rsp := 'OK';
          xpos := strtointdef(ExtraeElemStrSep(TabCmnd[xcmnd].comando, 2, ' '), 0);
          if xpos in [1..MaxPosCarga] then
          begin
            if (TPosCarga[xpos].estatus in [8]) then
            begin
              if ReanudaDespacho(xpos) then
              begin
              end;
            end;
          end;
        end
        else if (ss = 'TOTAL') then
        begin
          xpos := StrToIntDef(ExtraeElemStrSep(TabCmnd[xcmnd].Comando, 2, ' '), 0);
          rsp := 'OK';
          with TPosCarga[xpos] do
          begin
            if (estatus <> 1) then
            begin
              rsp := 'Posicion no disponible';
              SwAplicaCmnd := True;
            end
            else begin
              if TabCmnd[xcmnd].SwNuevo then
              begin
                swtotales := True;
                TabCmnd[xcmnd].SwNuevo := false;
              end;
              if (not swtotales) or (SecondsBetween(Now, HoraTotales) <= 10) then
              begin
                rsp := 'OK' + FormatFloat('0.000', ToTalLitros[1]) + '|' + FormatoMoneda(ToTalLitros[1] * LPrecios[TComb[1]]) + '|' + FormatFloat('0.000', ToTalLitros[2]) + '|' + FormatoMoneda(ToTalLitros[2] * LPrecios[TComb[2]]) + '|' + FormatFloat('0.000', ToTalLitros[3]) + '|' + FormatoMoneda(ToTalLitros[3] * LPrecios[TComb[3]]) + '|';
                SwAplicaCmnd := True;
              end
              else
                SwAplicaCmnd := False;
            end;
          end;
        end
        else if (ss = 'CPREC') then
        begin
          precios := ExtraeElemStrSep(TabCmnd[xcmnd].comando, 2, ' ');
          for xpos := 1 to MaxPosCarga do
          begin
            with TPosCarga[xpos] do
              if xpos <= MaximoDePosiciones then
              begin
                for i := 1 to NoComb do
                begin
                  precioComb := StrToFloatDef(ExtraeElemStrSep(precios, TComb[i], '|'), -1);
                  if precioComb = -1 then
                  begin
                    rsp := 'El precio ' + IntToStr(i) + ' es incorrecto|';
                    Exit;
                  end;
                  if precioComb <= 0 then
                    Continue;
                  LPrecios[TComb[i]] := precioComb;
                  AgregaLog('E> Cambio de precios: ' + inttoclavenum(xpos, 2));
                  AgregaLog('PrecioComb: ' + FloatToStr(precioComb));
                  if TPosCarga[xpos].DigitosGilbarco = 6 then
                  begin
                    if CambiaPrecio6(xpos, TMang[i], 1, precioComb) then
                    begin
                      Sleep(200);
                      if not CambiaPrecio6(xpos, i, 2, precioComb) then
                        rsp := 'Error en cambio de precios';
                    end
                    else
                      rsp := 'Error en cambio de precios';
                  end
                  else
                  begin
                    if CambiaPrecio8(xpos, TMang[i], 1, precioComb) then
                    begin
                      Sleep(200);
                      if not CambiaPrecio8(xpos, i, 2, precioComb) then
                        rsp := 'Error en cambio de precios';
                    end
                    else
                      rsp := 'Error en cambio de precios';
                  end;
                end;
              end;
          end;
        end
        else
          rsp := 'Comando no Soportado o no Existe';
        TabCmnd[xcmnd].SwNuevo := false;
        if SwAplicaCmnd then
        begin
          if rsp = '' then
            rsp := 'OK';
          TabCmnd[xcmnd].SwResp := true;
          TabCmnd[xcmnd].Respuesta := rsp;
          RegistraUltimoFlujo(TabCmnd[xcmnd].Comando, rsp);
          AgregaLog(LlenaStr(TabCmnd[xcmnd].comando, 'I', 40, ' ') + ' Respuesta: ' + TabCmnd[xcmnd].Respuesta);
        end;
      end;
    end;
  except
    on e:Exception do begin
      AgregaLog('Error ProcesaComandos: '+e.Message);
      GuardarLog(0);
    end;
  end;
end;

function TSQLGReader.ValidaCifra(xvalor: real; xenteros, xdecimales: byte): string;
var
  xmax, xaux: real;
  i: integer;
begin
  if xvalor < -0.0001 then
  begin
    result := 'Valor negativo no permitido';
    exit;
  end;
  xmax := 1;
  for i := 1 to xenteros do
    xmax := xmax * 10;
  if xvalor > (xmax - 0.0000000001) then
  begin
    result := 'Valor excede maximo permitido';
    exit;
  end;
  xaux := AjustaFloat(xvalor, xdecimales);
  if abs(xaux - xvalor) > 0.000000001 then
  begin
    if xdecimales = 0 then
      result := 'Solo se permiten valores enteros'
    else
      result := 'Numero de decimales excede maximo permitido';
    exit;
  end;
  result := 'OK';
end;

function TSQLGReader.Autoriza(PosCarga: integer): boolean;
begin
  result := (TransmiteComando($10, PosCarga, ''));
end;

function TSQLGReader.DetenerDespacho(xNPos: integer): boolean;
begin
  result := (TransmiteComando($30, xNPos, ''));
end;

function TSQLGReader.ReanudaDespacho(PosCarga: integer): boolean;
begin
  result := (TransmiteComando($10, PosCarga, ''));
end;

function TSQLGReader.PonNivelPrecio(xNPos, xNPrec: integer): boolean;
var
  sPriceLevel, sDataBlock: string;
begin
  if (xNPrec = 1) then
    sPriceLevel := #$F4
  else
    sPriceLevel := #$F5;
  sDataBlock := sPriceLevel + #$FB;
  sDataBlock := #$FF + DLChar(sDataBlock) + sDataBlock;
  sDataBlock := sDataBlock + LrcCheckChar(sDataBlock) + #$F0;
  result := (TransmiteComando($20, xNPos, sDataBlock));
end;

function TSQLGReader.EnviaPresetFlu(xpos: integer; xsube: boolean): boolean;
var
  ximporte: real;
  xTagFlu: integer;
begin
  result := true;
  try
    if TipoClb[1] = '5' then
    begin
      if xsube then
        ximporte := StrToIntDef(ValorOn, 0) / 100
      else
        ximporte := StrToIntDef(ValorOff, 0) / 100;
    end
    else if xsube then
    begin
      xTagFlu := IfThen(TPosCarga[xpos].EsDiesel, tagx[2], tagx[1]);
      ximporte := StrToIntDef(IfThen(TPosCarga[xpos].EsDiesel, ValorXD, ValorX) + inttostr(xTagFlu), 0) / 100;
    end
    else
      ximporte := StrToIntDef(IfThen(TPosCarga[xpos].EsDiesel, ValorXD, ValorX) + '0', 0) / 100;
    AgregaLog('Preset Posicion ' + inttoclavenum(xpos, 2) + ' $' + FormatoMoneda(ximporte));
    if TPosCarga[xPos].DigitosGilbarco=6 then
    begin
      if EnviaPresetBomba6(xpos, 1, 1, ximporte, 0) then
      begin
        if Autoriza(xpos) then
        begin
          TPosCarga[xpos].SwPreset := true;
        end
        else
          result := false;
      end
      else
        result := false;
    end
    else
    begin
      if EnviaPresetBomba8(xpos, 1, 1, ximporte, 0) then
      begin
        if Autoriza(xpos) then
        begin
          TPosCarga[xpos].SwPreset := true;
        end
        else
          result := false;
      end
      else
        result := false;
    end;
  except
    result := false;
  end;
end;

function TSQLGReader.EnviaPresetFluAct(xpos, xmang: integer; rpesos: real): boolean;
begin
  // Envia preset + autoriza para una manguera con un monto dado por el
  // llamador. La reutilizan tanto FLUACT como el Flujo por Vehiculo (OCC/OCL).
  result := true;
  try
    AgregaLog('Preset especial Posicion ' + inttoclavenum(xpos, 2) + ' Manguera ' + IntToStr(xmang) + ' $' + FormatoMoneda(rpesos));
    if TPosCarga[xPos].DigitosGilbarco = 6 then
    begin
      if EnviaPresetBomba6(xpos, xmang, 1, rpesos, 0) then
      begin
        if Autoriza(xpos) then
          TPosCarga[xpos].SwPreset := true
        else
          result := false;
      end
      else
        result := false;
    end
    else
    begin
      if EnviaPresetBomba8(xpos, xmang, 1, rpesos, 0) then
      begin
        if Autoriza(xpos) then
          TPosCarga[xpos].SwPreset := true
        else
          result := false;
      end
      else
        result := false;
    end;
  except
    result := false;
  end;
end;

procedure TSQLGReader.CargaFlujoAct;
var
  config: TIniFile;
  texto: string;
begin
  if not (TipoClb[1] in ['5', '8']) then Exit;
  config := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'PDISPENSARIOS.ini');
  try
    texto := Trim(config.ReadString('CONF', 'ConfAdic', ''));
  finally
    config.Free;
  end;
  CargaFlujoBase(texto);
end;

procedure TSQLGReader.CargaFlujoBase(const texto: string);
var
  valores: TFlujoPos;
  porComb: array[1..2] of Integer; // 1 = gasolina, 2 = diesel
  xpos, xmang, i, j, cantidad, porcentaje: integer;
  elemento, mangueras, valor: string;
begin
  for xpos := 1 to MaximoDePosiciones do
    for j := 1 to 3 do
      valores[xpos, j] := -1;
  if Trim(texto) = '' then
    raise Exception.Create('ConfAdic no contiene porcentajes');

  if Pos(':', texto) > 0 then
  begin
    // Por posicion: pos:m1,m2,m3;pos:m1,m2,m3 (el indice es el numero de manguera).
    for i := 1 to NoElemStrSep(texto, ';') do
    begin
      elemento := Trim(ExtraeElemStrSep(texto, i, ';'));
      if elemento = '' then Continue;
      xpos := StrToIntDef(Trim(ExtraeElemStrSep(elemento, 1, ':')), -1);
      if (xpos < 1) or (xpos > MaxPosCarga) then
        raise Exception.Create('ConfAdic: posicion no valida en ['+elemento+']');
      mangueras := ExtraeElemStrSep(elemento, 2, ':');
      cantidad := NoElemStrSep(mangueras, ',');
      if (Trim(mangueras) = '') or (cantidad > 3) then
        raise Exception.Create('ConfAdic requiere de 1 a 3 porcentajes Pos: '+IntToStr(xpos));
      for j := 1 to cantidad do
      begin
        valor := Trim(ExtraeElemStrSep(mangueras, j, ','));
        if valor = '' then Continue; // manguera sin porcentaje
        porcentaje := StrToIntDef(valor, -1);
        if (Length(valor) <> 1) or (porcentaje < 0) or (porcentaje > 9) then
          raise Exception.Create('ConfAdic: porcentaje no valido Pos: '+IntToStr(xpos)+
            ' Manguera: '+IntToStr(j));
        valores[xpos, j] := porcentaje;
      end;
    end;
  end
  else
  begin
    // Por combustible: gasolina;diesel. Gasolina = combustibles 1 y 2, diesel = combustible 3.
    cantidad := NoElemStrSep(texto, ';');
    if cantidad > 2 then
      raise Exception.Create('ConfAdic requiere porcentaje de gasolina y diesel (gasolina;diesel)');
    porComb[1] := -1;
    porComb[2] := -1;
    for j := 1 to cantidad do
    begin
      valor := Trim(ExtraeElemStrSep(texto, j, ';'));
      porcentaje := StrToIntDef(valor, -1);
      if (Length(valor) <> 1) or (porcentaje < 0) or (porcentaje > 9) then
        raise Exception.Create('ConfAdic: porcentaje no valido para '+IfThen(j = 1, 'gasolina', 'diesel'));
      porComb[j] := porcentaje;
    end;
    for xpos := 1 to MaxPosCarga do
      with TPosCarga[xpos] do
        for i := 1 to NoComb do
          if TMang[i] in [1..3] then
            valores[xpos, TMang[i]] := porComb[IfThen(TComb[i] = 3, 2, 1)];
  end;

  // Toda manguera inicializada debe tener porcentaje antes de aplicar cualquier valor.
  for xpos := 1 to MaxPosCarga do
    for i := 1 to TPosCarga[xpos].NoComb do
    begin
      xmang := TPosCarga[xpos].TMang[i];
      if not (xmang in [1..3]) then
        raise Exception.Create('Manguera no valida para FLUACT Pos: '+IntToStr(xpos));
      if valores[xpos, xmang] < 0 then
        raise Exception.Create('Falta porcentaje en ConfAdic Pos: '+IntToStr(xpos)+
          ' Manguera: '+IntToStr(xmang));
    end;

  for xpos := 1 to MaxPosCarga do
    with TPosCarga[xpos] do
    begin
      for i := 1 to NoComb do
      begin
        xmang := TMang[i];
        TAdicf[xpos,xmang] := valores[xpos, xmang];
        FluActConfigurado[xmang] := True;
        AgregaLog('Base FLUACT cargada en memoria desde ConfAdic Pos: '+IntToStr(xpos)+
          ' Manguera: '+IntToStr(xmang)+' Porcentaje: '+IntToStr(valores[xpos, xmang]));
      end;
    end;
end;

procedure TSQLGReader.GuardaFlujoBase;
var
  config: TIniFile;
  xpos, xmang, i, maxMang: integer;
  texto, mangueras: string;
begin
  // Guarda los porcentajes en memoria por posicion: pos:m1,m2,m3 (vacio = manguera inexistente).
  texto := '';
  for xpos := 1 to MaxPosCarga do
    with TPosCarga[xpos] do
    begin
      if NoComb = 0 then Continue;
      maxMang := 0;
      for i := 1 to NoComb do
      begin
        if (not (TMang[i] in [1..3])) or (not FluActConfigurado[TMang[i]]) then
        begin
          AgregaLog('ConfAdic no se actualiza, falta porcentaje Pos: '+IntToStr(xpos)+
            ' Manguera: '+IntToStr(TMang[i]));
          Exit;
        end;
        if TMang[i] > maxMang then maxMang := TMang[i];
      end;
      mangueras := '';
      for xmang := 1 to maxMang do
      begin
        if xmang > 1 then mangueras := mangueras + ',';
        for i := 1 to NoComb do
          if TMang[i] = xmang then
          begin
            mangueras := mangueras + IntToStr(TAdicf[xpos, xmang]);
            Break;
          end;
      end;
      if texto <> '' then texto := texto + ';';
      texto := texto + IntToStr(xpos) + ':' + mangueras;
    end;
  if texto = '' then Exit;

  config := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'PDISPENSARIOS.ini');
  try
    config.WriteString('CONF', 'ConfAdic', texto);
  finally
    config.Free;
  end;
  ConfAdic := texto;
  AgregaLog('ConfAdic actualizado desde FLUACT: ' + texto);
end;

function TSQLGReader.Importe9(xbb, xmang, xvalor: integer): real;
begin
  // $9,BBM.P%: BB posicion (17 = todas), M manguera (5 = todas), P proteccion, % porcentaje
  Result := (900000 + xbb * 1000 + xmang * 100 + xvalor) / 100;
end;

function TSQLGReader.ValorObjetivo8(xpos, xmang: integer): integer;
begin
  Result := ProtGilbarco * 10 + IfThen(FluMin8, 0, TAdicf[xpos, xmang]);
end;

function TSQLGReader.CodigoProteccion8(const valores: string): integer;
var
  i: integer;
  valor: string;
begin
  // Traduce los litros de NuevoAdic (1, 10, 20) al modo de la 4064; con varios toma el mayor
  Result := 0;
  for i := 1 to NoElemStrSep(valores, ';') do
  begin
    valor := Trim(ExtraeElemStrSep(valores, i, ';'));
    if valor = '' then
      Continue;
    case StrToIntDef(valor, -1) of
      1: Result := Max(Result, 1);
      10: Result := Max(Result, 2);
      20: Result := Max(Result, 3);
    else
      AgregaLog('Proteccion ignorada por no estar permitida: ' + valor + ' litros');
    end;
  end;
end;

function TSQLGReader.Cola8Ocupada: boolean;
begin
  Result := Recalcula8 or (NCola8 > 0) or (PosCola8 <> 0);
end;

function TSQLGReader.HayFlujoVehiculo: boolean;
var
  xpos: integer;
begin
  Result := False;
  for xpos := 1 to MaxPosCarga do
    if TPosCarga[xpos].PasoPresetVehiculo in pvEnProceso then
    begin
      Result := True;
      Exit;
    end;
end;

procedure TSQLGReader.CalculaCola8;
var
  objetivo: array[1..MaxPos8, 1..3] of integer; // -2 = manguera no aplica
  distintos: array[0..99] of integer;
  nDist, xpos, xmang, i, g, costo, mejorCosto, nPos: integer;
  mejorG: integer;

  function Base(p, m: integer): integer;
  begin
    if g >= 0 then
      Result := g
    else
      Result := TAplicado8[p, m];
  end;

  // Comandos de la posicion: uno por manguera distinta o uno general (vpos) mas excepciones
  function CostoPos(p: integer; var vpos: integer): integer;
  var
    m, k, cambios, c: integer;
  begin
    vpos := -1;
    cambios := 0;
    for m := 1 to 3 do
      if (objetivo[p, m] >= 0) and (Base(p, m) <> objetivo[p, m]) then
        inc(cambios);
    Result := cambios;
    if cambios < 2 then
      Exit;
    for k := 1 to 3 do
      if objetivo[p, k] >= 0 then
      begin
        c := 1;
        for m := 1 to 3 do
          if (objetivo[p, m] >= 0) and (objetivo[p, m] <> objetivo[p, k]) then
            inc(c);
        if c < Result then
        begin
          Result := c;
          vpos := objetivo[p, k];
        end;
      end;
  end;

  function CostoTotal: integer;
  var
    p, vpos: integer;
  begin
    Result := 0;
    if g >= 0 then
      inc(Result);
    for p := 1 to nPos do
      inc(Result, CostoPos(p, vpos));
  end;

  procedure Agrega(xbb, xm, xvalor: integer);
  begin
    if NCola8 >= MaxCola8 then
      raise Exception.Create('Demasiados comandos de flujo TipoClb 8');
    inc(NCola8);
    Cola8[NCola8].BB := xbb;
    Cola8[NCola8].M := xm;
    Cola8[NCola8].Valor := xvalor;
    AgregaLog('Comando flujo TipoClb 8 #' + IntToStr(NCola8) + ': $' + FormatoMoneda(Importe9(xbb, xm, xvalor)));
  end;

  // Candidatos: ninguno (-1) o un valor objetivo existente
  function Candidato(idx: integer): integer;
  begin
    if idx = 0 then
      Result := -1
    else
      Result := distintos[idx - 1];
  end;

  procedure AgregaDistinto(v: integer);
  var
    k: integer;
  begin
    for k := 0 to nDist - 1 do
      if distintos[k] = v then
        Exit;
    distintos[nDist] := v;
    inc(nDist);
  end;

var
  vpos, gi: integer;
begin
  NCola8 := 0;
  nPos := Min(MaxPosCarga, MaxPos8);
  nDist := 0;
  for xpos := 1 to nPos do
    for xmang := 1 to 3 do
      objetivo[xpos, xmang] := -2;
  for xpos := 1 to MaxPosCarga do
    with TPosCarga[xpos] do
    begin
      if (NoComb = 0) or SwDesHabil then
        Continue;
      if xpos > MaxPos8 then
      begin
        AgregaLog('Posicion ' + IntToStr(xpos) + ' fuera de rango para TipoClb 8');
        Continue;
      end;
      for i := 1 to NoComb do
      begin
        xmang := TMang[i];
        if not (xmang in [1..3]) then
          Continue;
        if not (FluMin8 or FluActConfigurado[xmang]) then
        begin
          AgregaLog('Falta porcentaje en ConfAdic Pos: ' + IntToStr(xpos) + ' Manguera: ' + IntToStr(xmang));
          Continue;
        end;
        objetivo[xpos, xmang] := ValorObjetivo8(xpos, xmang);
        AgregaDistinto(objetivo[xpos, xmang]);
      end;
    end;

  // Busca si conviene un comando general (17,5) con menos comandos en total
  mejorCosto := MaxInt;
  mejorG := -1;
  for gi := 0 to nDist do
  begin
    g := Candidato(gi);
    costo := CostoTotal;
    if costo < mejorCosto then
    begin
      mejorCosto := costo;
      mejorG := g;
    end;
  end;

  // Arma la cola: general (17,5), por posicion y por manguera de la posicion
  g := mejorG;
  if g >= 0 then
    Agrega(PosTodas8, MangTodas8, g);
  for xpos := 1 to nPos do
  begin
    CostoPos(xpos, vpos);
    if vpos >= 0 then
    begin
      Agrega(xpos, MangTodas8, vpos);
      for xmang := 1 to 3 do
        if (objetivo[xpos, xmang] >= 0) and (objetivo[xpos, xmang] <> vpos) then
          Agrega(xpos, xmang, objetivo[xpos, xmang]);
    end
    else
      for xmang := 1 to 3 do
        if (objetivo[xpos, xmang] >= 0) and (Base(xpos, xmang) <> objetivo[xpos, xmang]) then
          Agrega(xpos, xmang, objetivo[xpos, xmang]);
  end;
  AgregaLog('Flujo TipoClb 8: ' + IntToStr(NCola8) + ' comando(s), proteccion ' + IntToStr(ProtGilbarco) +
    IfThen(FluMin8, ', minimo', ', estandar'));
end;

procedure TSQLGReader.AplicaCmnd8(const cmd: TCmnd8);
var
  xpos, xmang: integer;
begin
  for xpos := 1 to Min(MaxPosCarga, MaxPos8) do
    if (cmd.BB = PosTodas8) or (cmd.BB = xpos) then
      for xmang := 1 to 3 do
        if (cmd.M = MangTodas8) or (cmd.M = xmang) then
        begin
          TAplicado8[xpos, xmang] := cmd.Valor;
          ProgramaReaplicaFluAct(xpos, xmang);
        end;
end;

// Cada manguera se reaplica MinutosReaplicaFluAct minutos despues de aplicarse, mas 0 a 3 minutos al azar
procedure TSQLGReader.ProgramaReaplicaFluAct(xpos, xmang: integer);
begin
  TPosCarga[xpos].HoraReaplicaFluAct[xmang] := IncSecond(Now, MinutosReaplicaFluAct * 60 + Random(181));
end;

procedure TSQLGReader.ReaplicaFluAct(xpos: integer);
var
  xmang: integer;
begin
  if not (TipoClb[1] in ['5', '8']) then
    Exit;
  with TPosCarga[xpos] do
    for xmang := 1 to 3 do
      if (HoraReaplicaFluAct[xmang] > 0) and (Now >= HoraReaplicaFluAct[xmang]) then
      begin
        HoraReaplicaFluAct[xmang] := 0;
        AgregaLog('Reaplica FLUACT Pos: ' + IntToStr(xpos) + ' Manguera: ' + IntToStr(xmang));
        RegistraUltimoFlujo('FLUACT', 'OK');
        if TipoClb[1] = '8' then
        begin
          TAplicado8[xpos, xmang] := -1;
          Recalcula8 := True;
        end
        else
        begin
          FluActPendiente[xmang] := True;
          FluAct := True;
        end;
      end;
end;

procedure TSQLGReader.ProcesaFlujo8(xpos: integer);
var
  i, j, xmang: integer;
  libre: boolean;
begin
  with TPosCarga[xpos] do
  begin
    // El preset autoriza la posicion; se detiene a los 500 ms aun con Estatus=9
    if (PosCola8 = xpos) and (FluActMang <> 0) then
    begin
      if (MilliSecondsBetween(Now, HoraPresetFluAct) >= 500) and DetenerDespacho(xpos) then
      begin
        AgregaLog('Se detuvo despacho flujo TipoClb 8 Pos: ' + IntToStr(xpos) +
          ' $' + FormatoMoneda(Importe9(Cola8[ICola8].BB, Cola8[ICola8].M, Cola8[ICola8].Valor)));
        AplicaCmnd8(Cola8[ICola8]);
        for i := ICola8 to NCola8 - 1 do
          Cola8[i] := Cola8[i + 1];
        dec(NCola8);
        FluActMang := 0;
        PosCola8 := 0;
        ICola8 := 0;
      end;
      Exit;
    end;
    if (PosCola8 <> 0) or (not Swflu) or (Estatus <> 1) or SwDesHabil or (NoComb = 0) then
      Exit;
    if not (Recalcula8 or (NCola8 > 0)) then
      Exit;
    // Los presets generales alterarian una venta con flujo por vehiculo
    if HayFlujoVehiculo then
      Exit;
    if Recalcula8 then
    begin
      Recalcula8 := False;
      CalculaCola8;
    end;
    // Primer comando que no se traslapa con uno anterior pendiente y se envia por esta posicion
    for i := 1 to NCola8 do
    begin
      libre := True;
      for j := 1 to i - 1 do
        if ((Cola8[j].BB = PosTodas8) or (Cola8[i].BB = PosTodas8) or (Cola8[j].BB = Cola8[i].BB)) and
           ((Cola8[j].M = MangTodas8) or (Cola8[i].M = MangTodas8) or (Cola8[j].M = Cola8[i].M)) then
        begin
          libre := False;
          Break;
        end;
      if libre and ((Cola8[i].BB = PosTodas8) or (Cola8[i].BB = xpos)) then
      begin
        xmang := TMang[1];
        for j := 1 to NoComb do
          if TMang[j] = Cola8[i].M then
            xmang := TMang[j];
        if EnviaPresetFluAct(xpos, xmang, Importe9(Cola8[i].BB, Cola8[i].M, Cola8[i].Valor)) then
        begin
          FluActMang := xmang;
          HoraPresetFluAct := Now;
          PosCola8 := xpos;
          ICola8 := i;
        end;
        Exit;
      end;
    end;
  end;
end;

function TSQLGReader.IniciaPresetVehiculo(xpos, xmang: integer; pesos, litros: real): string;
var
  porcentaje: integer;
  enviado: boolean;
begin
  Result := 'OK';
  with TPosCarga[xpos] do
  begin
    // Sin una base conocida no cambiar el flujo ni inventar un porcentaje de retorno.
    if not (xmang in [1..3]) then
      Result := 'Manguera no valida para flujo por vehiculo'
    else if (TipoClb[1] in ['5', '8']) and (not FluActConfigurado[xmang]) then
      Result := 'Falta porcentaje de flujo en ConfAdic para esta manguera'
    else if (TipoClb[1] = '8') and (xpos > MaxPos8) then
      Result := 'Posicion no valida para flujo por vehiculo'
    else if (TipoClb[1] = '8') and Cola8Ocupada then
      Result := 'Programacion de flujo pendiente';
    if Result <> 'OK' then
    begin
      swflujovehiculo := false;
      Exit;
    end;

    if FluAct or (FluActMang <> 0) or FluActPendiente[1] or
       FluActPendiente[2] or FluActPendiente[3] then
    begin
      swflujovehiculo := false;
      Result := 'Programacion FLUACT pendiente';
      Exit;
    end;
    MangPresetVehiculo := xmang;
    PesosPresetVehiculo := pesos;
    LitrosPresetVehiculo := litros;
    case TipoClb[1] of
      '5': ValorFlujoOriginal := (80000 + xpos * 100 + xmang * 10 + TAdicf[xpos,xmang]) / 100;
      '8': begin
             // Restaura lo aplicado; se desconoce mientras dura el flujo por vehiculo
             if TAplicado8[xpos,xmang] >= 0 then
               ValorFlujoOriginal := Importe9(xpos, xmang, TAplicado8[xpos,xmang])
             else
               ValorFlujoOriginal := Importe9(xpos, xmang, ValorObjetivo8(xpos, xmang));
             TAplicado8[xpos,xmang] := -1;
           end;
      '2': ValorFlujoOriginal := TAdicf[xpos,1];
    else
      porcentaje := IfThen(EsDiesel, tagx[2], tagx[1]);
      ValorFlujoOriginal := StrToIntDef(
        IfThen(EsDiesel, ValorXD, ValorX) + IntToStr(porcentaje), 0) / 100;
    end;
    AgregaLog('Flujo original guardado Pos: '+IntToStr(xpos)+
      ' Manguera: '+IntToStr(xmang)+' Preset: '+FormatoMoneda(ValorFlujoOriginal));

    // El flujo enviado a esta posicion se reenvia a otra
    if (PosFlu = xpos) and (StFlu in [2,12]) then
    begin
      DetenerDespacho(xpos);
      Sleep(200);
      StFlu := IfThen(StFlu = 2, 1, 11);
      PosFlu := 0;
    end;
    HoraPresetVehiculo := Now;
    PasoPresetVehiculo := pvEsperaEspecial;
    if TipoClb[1] = '8' then
      enviado := EnviaPresetFluAct(xpos, xmang, Importe9(xpos, xmang, ProtGilbarco * 10 + flujovehiculo))
    else
      enviado := EnviaPresetFluAct(xpos, xmang, (80000 + xpos * 100 + xmang * 10 + flujovehiculo) / 100);
    if not enviado then
    begin
      PasoPresetVehiculo := pvCancelacion;
      Result := 'No se pudo prefijar/autorizar flujo por vehiculo';
    end;
  end;
end;

procedure TSQLGReader.ProcesaPresetVehiculo(xpos, estatusRecibido: integer);
var
  enviado: boolean;
  pasoAnterior: Integer;
begin
  with TPosCarga[xpos] do
  begin
    if (PasoPresetVehiculo = pvEsperaVenta) and (estatusRecibido in [2, 3, 8, 9]) then
      PasoPresetVehiculo := pvVenta;
    if (PasoPresetVehiculo = pvVenta) and (estatusRecibido = 1) then
    begin
      PasoPresetVehiculo := pvRestaura;
      HoraPresetVehiculo := Now;
      AgregaLog('Restauracion de flujo pendiente Pos: '+IntToStr(xpos));
    end;
    if not (PasoPresetVehiculo in pvEnProceso) then
      Exit;
    if SecondsBetween(Now, HoraPresetVehiculo) >= 30 then
    begin
      PasoPresetVehiculo := pvError;
      DetenerDespacho(xpos);
      AgregaLog('Error flujo vehiculo Pos: '+IntToStr(xpos)+
        ': tiempo agotado en secuencia de venta/restauracion, requiere DVC');
      Exit;
    end;
    if estatusRecibido = 0 then
      Exit;
    pasoAnterior := PasoPresetVehiculo;
    case PasoPresetVehiculo of
      pvCancelacion:
         if estatusRecibido = 1 then
           PasoPresetVehiculo := pvRestaura
         else if estatusRecibido in [2, 9] then
           DetenerDespacho(xpos);
      pvEsperaEspecial: if estatusRecibido = 9 then
         begin
           if DetenerDespacho(xpos) then
           begin
             PasoPresetVehiculo := pvEsperaDisponible;
             AgregaLog('Se detuvo despacho flujo vehiculo Pos: '+IntToStr(xpos));
           end;
         end;
      pvEsperaDisponible: if estatusRecibido in [1, 5] then
         begin
           AgregaLog('Preset real flujo vehiculo Pos: '+IntToStr(xpos)+
             ' Pesos: '+FormatoMoneda(PesosPresetVehiculo)+
             ' Litros: '+FormatoMoneda(LitrosPresetVehiculo));
           if (PesosPresetVehiculo = 0) and (LitrosPresetVehiculo = 0) then
             enviado := true // OCC libre: solo autorizar, igual que el camino normal
           else if DigitosGilbarco = 6 then
             enviado := EnviaPresetBomba6(xpos, MangPresetVehiculo, 1,
               PesosPresetVehiculo, LitrosPresetVehiculo)
           else
             enviado := EnviaPresetBomba8(xpos, MangPresetVehiculo, 1,
               PesosPresetVehiculo, LitrosPresetVehiculo);
           if enviado then
           begin
             // Autoriza en la misma consulta; si falla se reintenta en pvAutorizaVenta.
             if Autoriza(xpos) then
             begin
               PasoPresetVehiculo := pvEsperaVenta;
               SwPreset := true;
               AgregaLog('Se autorizo preset real flujo vehiculo Pos: '+IntToStr(xpos));
             end
             else
               PasoPresetVehiculo := pvAutorizaVenta;
           end;
         end;
      pvAutorizaVenta: if estatusRecibido in [1, 5] then
         begin
           if Autoriza(xpos) then
           begin
             PasoPresetVehiculo := pvEsperaVenta;
             SwPreset := true;
             AgregaLog('Se autorizo preset real flujo vehiculo Pos: '+IntToStr(xpos));
           end;
         end;
      pvRestaura: if estatusRecibido = 1 then
         begin
           if TipoClb[1] = '2' then
           begin
             MandaFlujoPos(xpos, Round(ValorFlujoOriginal));
             PasoPresetVehiculo := pvFinRestauracion;
           end
           else
           begin
             if TipoClb[1] in ['5', '8'] then
               enviado := EnviaPresetFluAct(xpos, MangPresetVehiculo, ValorFlujoOriginal)
             else
               enviado := EnviaPresetFluAct(xpos, 1, ValorFlujoOriginal);
             if enviado then PasoPresetVehiculo := pvEsperaRestauracion;
           end;
         end;
      pvEsperaRestauracion: if estatusRecibido = 9 then
         begin
           if DetenerDespacho(xpos) then
             PasoPresetVehiculo := pvFinRestauracion;
         end;
      pvFinRestauracion: if estatusRecibido = 1 then
         begin
           AgregaLog('Flujo original restaurado Pos: '+IntToStr(xpos)+
             ' Valor: '+FormatoMoneda(ValorFlujoOriginal));
           if TipoClb[1] = '8' then
             TAplicado8[xpos, MangPresetVehiculo] := Round(ValorFlujoOriginal * 100) mod 100;
           swflujovehiculo := false;
           PasoPresetVehiculo := pvLibre;
         end;
    end;
    if PasoPresetVehiculo <> pasoAnterior then
      HoraPresetVehiculo := Now;
  end;
end;

procedure TSQLGReader.Timer1Timer(Sender: TObject);
label
  L01;
var
  xvolumen, n1, n2, n3: real;
  xcomb, xpos, xp, xgrade, i, xsuma, estatusRecibido, xflumang: integer;
  xtotallitros: array[1..4] of real;
begin
  try
    try
      Inc(xTurnoSocket);
      if xTurnoSocket>3 then
        xTurnoSocket:=1;

      if ContadorAlarma >= 10 then
      begin
        if ContadorAlarma = 10 then
          AgregaLog('Error Comunicacion Dispensarios');
      end;

      if CmndNuevo then
        ProcesaComandos;

      if (swespera) and ((now - horaespera) > 3 * tmsegundo) then
        swespera := false;
      if not SwEspera then
      begin
        if not SwPasoBien then
        begin
          swespera := false;
          inc(ContadorAlarma);
          goto L01;
        end;
        SwPasoBien := false;
        SwEspera := true;
        HoraEspera := Now;
        if PosCiclo in [1..MaxPosCarga] then
          with TPosCarga[PosCiclo] do
          begin
            try
              case NumPaso of
                0:
                  if (estatus = 1) and (SwNivelPrecio) and (PasoPresetVehiculo = pvLibre) then
                  begin     // NIVEL DE PRECIOS
                    if (Now >= HoraNivelPrecio) then
                    begin
                      if not swdeshabil then
                      begin   // no polea los que estan deshabilitados
                        AgregaLog('E> Pon Nivel Precio: ' + inttoclavenum(PosCiclo, 2));
                        if PonNivelPrecio(PosCiclo, 1) then
                        begin
                          swnivelprecio := false;
                        end;
                      end;
                    end;
                  end;
                1:if (stciclo=xciclo)or(Estatus>1)or(SwPreset)or(PasoPresetVehiculo in pvEnProceso)or
                     ((PosFlu=PosCiclo)and(StFlu in [2,12])) then
                  begin                           // ESTATUS
                    try
                      if (not swdeshabil) and ((not SinComunicacion) or (SecondsBetween(Now, HoraDesconexion) >= RandomRange(55, 65))) then
                      begin   // no polea los que estan deshabilitados
                        EstatusAnt := Estatus;
                        estatusRecibido := DameEstatus(PosCiclo);    // Aqui bota cuando no hay posicion activa
                        AgregaLog('Se solicito estatus Pos: '+IntToStr(PosCiclo));
                        // Una falla aislada conserva el ultimo estatus conocido
                        if estatusRecibido = 0 then
                        begin
                          inc(FallosEstat);
                          if (Estatusant <> 0) and (FallosEstat < MaxFallasEstatus) then
                          begin
                            AgregaLog('Sin respuesta de estatus Pos '+IntToStr(PosCiclo)+' ('+IntToStr(FallosEstat)+'), se conserva estatus '+IntToStr(Estatusant));
                            estatus:=estatusant;
                          end
                          else
                            estatus:=0;
                        end
                        else
                        begin
                          FallosEstat:=0;
                          SinComunicacion:=False;
                          estatus:=estatusRecibido;
                          // Una venta interrumpida por falta de comunicacion se procesa como fin de venta
                          if (Estatusant = 0) and swcargando and (estatus = 1) then
                          begin
                            AgregaLog('Pos '+IntToStr(PosCiclo)+' recupera comunicacion tras venta en curso, se procesa fin de venta');
                            estatus:=3;
                            SwNivelPrecio := true;
                            HoraNivelPrecio := Now + 5 * TMSegundo;
                          end;
                        end;
                        // Revisar una sola vez por posicion al iniciar con Run.
                        // Sin respuesta (0), esperar la primera lectura valida.
                        if SwRevisaAutorizadoRun and (estatusRecibido <> 0) then
                        begin
                          if estatusRecibido = 9 then
                          begin
                            if EjecutaComando('DVC '+IntToStr(PosCiclo)) > 0 then
                            begin
                              SwRevisaAutorizadoRun := false;
                              AgregaLog('Run: DVC encolado para posicion autorizada '+IntToStr(PosCiclo));
                            end;
                          end
                          else
                            SwRevisaAutorizadoRun := false;
                        end;
                        if estatus>1 then
                          SwPreset:=False;
                        EstatusDispensarios;
                        ContadorAlarma := 0;
                        if (Estatusant = 0) and (estatus = 1) then
                        begin
                          SwNivelPrecio := true;
                          HoraNivelPrecio := Now + 5 * TMSegundo;
                          Swleeventa := true;
                          SwTotales := true;
                          SwTotalesLeidos := false;
                          SinComunicacion := False;
                        end;
                        if (EstatusAnt in [3, 4]) and (Estatus = 1) then
                        begin // Termina Venta
                          swcargando := false;
                          SwTotalesLeidos := false;
                          if EsperaFinVenta = 1 then
                            Estatus := 4
                          else
                            SwTotales := true;
                        end;
                        if estatus = 2 then
                        begin
                          PosActual := 0;
                          SwTotalesLeidos := false;
                        end;
                        // Una venta en curso se sigue sondeando en cada ciclo
                        if (estatusant = 0) and (estatus = 0) and (not swcargando) then
                        begin
                          SinComunicacion := True;
                          HoraDesconexion := Now;
                        end;
                        // No usar el estado anterior cuando falla la consulta.
                        ProcesaPresetVehiculo(PosCiclo, estatusRecibido);
                        if PasoPresetVehiculo = pvLibre then begin
                        ReaplicaFluAct(PosCiclo);
                        Case TipoClb[1] of
                          '2':begin
                                if (Estatus=1)and(StFluPos=1)and(swflu) then begin   // Sube
                                  MandaFlujoPos(PosCiclo,TAdicf[PosCiclo,1]);
                                  StFluPos:=0;
                                end;
                                if (StFlu=11) then begin  // Baja todos
                                  MandaFlujoPos(23,0);
                                  StFlu:=0;
                                end;
                              end;
                          '8':ProcesaFlujo8(PosCiclo);
                         else begin
                            if (Estatus=1)and(Stflu=1)and(swflu) and (FluActMang=0) and
                               ((CombPendiente=0) or ((CombPendiente=3) and (EsDiesel)) or ((CombPendiente=1) and (not EsDiesel))) then begin // Manda Flu
                              if EnviaPresetFlu(PosCiclo,true) then begin
                                AgregaLog('Envio correcto preset flustd');
                                StFlu:=2;
                                PosFlu:=PosCiclo;
                                HoraFlu:=Now;
                                ReintentoFlu:=False;
                              end;
                            end;
                            if (Estatus=1)and(Stflu=11)and(swflu) and (FluActMang=0) and
                               ((CombPendiente=0) or ((CombPendiente=3) and (EsDiesel)) or ((CombPendiente=1) and (not EsDiesel))) then begin // Manda Flu
                              if EnviaPresetFlu(PosCiclo,false) then begin
                                AgregaLog('Envio correcto preset flumin');
                                StFlu:=12;
                                PosFlu:=PosCiclo;
                                HoraFlu:=Now;
                                ReintentoFlu:=False;
                              end;
                            end;
                            if (PosFlu=PosCiclo)and(stflu in[2,12])and(estatus in[2,9]) then begin // detener flu
                              if DetenerDespacho(PosFlu) then begin
                                AgregaLog('Se detuvo despacho flu');
                                if (DieselAdic) and (CombPendiente=0) then begin
                                  CombPendiente:=IfThen(EsDiesel,1,3);
                                  StFlu:=IfThen(stflu=2,1,11);
                                end
                                else begin
                                  stflu:=0;
                                  PosFlu:=0;
                                  CombPendiente:=0;
                                end;
                                SwEspMinimoCerrar:=False;
                              end;
                            end
                            else if (PosFlu=PosCiclo)and(stflu in[2,12])and(SecondsBetween(Now,HoraFlu)>=3) then begin
                              // La posicion no tomo el preset en 3 s: un reintento
                              DetenerDespacho(PosFlu);
                              if (not ReintentoFlu) and (estatusRecibido=1) then begin
                                Sleep(200);
                                ReintentoFlu:=EnviaPresetFlu(PosFlu,stflu=2);
                                if ReintentoFlu then begin
                                  AgregaLog('Reintento preset '+IfThen(stflu=2,'flustd','flumin'));
                                  HoraFlu:=Now;
                                end;
                              end
                              else
                                ReintentoFlu:=False;
                              if not ReintentoFlu then begin
                                AgregaLog('Posicion '+inttoclavenum(PosFlu,2)+' no respondio al preset '+IfThen(stflu=2,'FLUSTD','FLUMIN')+
                                  ' CombPendiente '+IntToStr(CombPendiente));
                                stflu:=0;
                                PosFlu:=0;
                                CombPendiente:=0;
                                SwEspMinimoCerrar:=False;
                              end;
                            end;
                         end;
                        end;
                        if (FluAct) and (swflu) and ((StFlu = 0) or (FluActMang <> 0)) then begin
                          // Solo una manguera nueva requiere posicion disponible.
                          if (FluActMang = 0) and (Estatus=1) then begin
                            xflumang := 1;
                            while (xflumang <= 3) and (FluActMang = 0) do begin
                              if FluActPendiente[xflumang] then
                                FluActMang := xflumang;
                              inc(xflumang);
                            end;
                            if FluActMang = 0 then
                              FluAct := False  // no quedan mangueras pendientes
                            else begin
                              // 8xx.yz: xx=posicion, y=manguera, z=porcentaje.
                              if EnviaPresetFluAct(PosCiclo, FluActMang,
                                  (80000 + PosCiclo * 100 + FluActMang * 10 +
                                   TAdicf[PosCiclo,FluActMang]) / 100) then
                                HoraPresetFluAct := Now
                              else
                                FluActMang := 0; // se reintenta en el siguiente ciclo
                            end;
                          end
                          // El preset autoriza la posicion; detener aun con Estatus=9.
                          else if (FluActMang <> 0) and
                                  (MilliSecondsBetween(Now, HoraPresetFluAct) >= 500) then begin
                            if DetenerDespacho(PosCiclo) then begin
                              AgregaLog('Se detuvo despacho fluact Pos: '+IntToStr(PosCiclo)+' Manguera: '+IntToStr(FluActMang));
                              FluActPendiente[FluActMang] := False;
                              ProgramaReaplicaFluAct(PosCiclo, FluActMang);
                              // Conservar el porcentaje base para restaurarlo tras una venta.
                              FluActMang := 0;
                            end;
                          end;
                        end;
                        end; // excluir FLUSTD/FLUMIN/FLUACT durante flujo por vehiculo
                      end;
                    except
                      on e:Exception do begin
                        DespliegaMemo4('Error Estatus Pos: ' + inttostr(PosCiclo));
                        AvanzaPosCiclo;
                        NumPaso := 1;
                        AgregaLog('Error NumPaso=1: '+e.Message);
                        GuardarLog(0);
                        exit;
                      end;
                    end;
                  end;
                2:
                  if (swleeventa) and (estatus > 0) then
                  begin       // LEE VENTA TERMINADA
                    if not swdeshabil then
                    begin   // no polea los que estan deshabilitados
                      if TPosCarga[PosCiclo].DigitosGilbarco = 6 then
                      begin
                        AgregaLog('E> FIN DE VENTA(6): ' + inttoclavenum(PosCiclo, 2));
                        if DameLecturas6(PosCiclo, PosActual, Volumen, Precio, Importe) then
                        begin
                          HoraOcc := Now;
                          xvolumen := ajustafloat(dividefloat(importe, precio), 3);
                          if abs(volumen - xvolumen) > 0.01 then
                            volumen := xvolumen;
                          AgregaLog('R> ' + FormatFloat('###,##0.00', Volumen) + ' / ' + FormatFloat('###,##0.00', precio) + ' / ' + FormatFloat('###,##0.00', importe));
                          swleeventa := false;
                        end;
                      end
                      else
                      begin
                        AgregaLog('E> FIN DE VENTA(8): ' + inttoclavenum(PosCiclo, 2));
                        if DameLecturas8(PosCiclo, PosActual, Volumen, Precio, Importe) then
                        begin
                          HoraOcc := Now;
                          xvolumen := ajustafloat(dividefloat(importe, precio), 3);
                          if abs(volumen - xvolumen) > 0.01 then
                            volumen := xvolumen;
                          AgregaLog('R> ' + FormatFloat('###,##0.00', Volumen) + ' / ' + FormatFloat('###,##0.00', precio) + ' / ' + FormatFloat('###,##0.00', importe));
                          swleeventa := false;
                        end;
                      end;

                      if PosActual > 0 then
                      begin
                        xcomb := CombustibleEnPosicion(PosCiclo, PosActual);
                        CombActual := xcomb;
                        MangActual := TMang[PosActual];
                      end;

                      ActualizaCampoJSON(PosCiclo,'Combustible',CombActual);
                      ActualizaCampoJSON(PosCiclo,'Manguera',MangActual);
                      ActualizaCampoJSON(PosCiclo,'HoraOcc',FormatDateTime('yyyy-mm-dd',HoraOcc)+'T'+FormatDateTime('hh:nn',HoraOcc));
                      ActualizaCampoJSON(PosCiclo,'Volumen',Volumen);
                      ActualizaCampoJSON(PosCiclo,'Precio',precio);
                      ActualizaCampoJSON(PosCiclo,'Importe',importe);
                    end;
                  end;
                3:
                  if (swtotales) and (estatus = 1) then
                  begin        // LEE TOTALES
                    if not swdeshabil then
                    begin   // no polea los que estan deshabilitados
                      if DigitosGilbarco = 6 then
                      begin
                        AgregaLog('E> Lee Totales(6): ' + inttoclavenum(PosCiclo, 2));
                        if DameTotales6(PosCiclo, xtotallitros[1], n1, xtotallitros[2], n2, xtotallitros[3], n3) then
                        begin
                          for i := 1 to nocomb do
                          begin
                            xcomb := Tcomb[i];
                            xp := PosicionDeCombustible(PosCiclo, xcomb);
                            if xp > 0 then
                            begin
                              TotalLitros[xp] := xtotallitros[xp];
                            end;
                          end;
                          ApplyTotalLitrosToJSON(PosCiclo,TotalLitros);
                          AgregaLog('R> ' + FormatFloat('###,###,##0.00', TotalLitros[1]) + ' / ' + FormatFloat('###,###,##0.00', TotalLitros[2]) + ' / ' + FormatFloat('###,###,##0.00', TotalLitros[3]));
                          SwTotales := false;
                          SwTotalesLeidos := true;
                          HoraTotales:=Now;
                        end;
                      end
                      else
                      begin
                        AgregaLog('E> Lee Totales(8): ' + inttoclavenum(PosCiclo, 2));
                        if DameTotales8(PosCiclo, xtotallitros[1], n1, xtotallitros[2], n2, xtotallitros[3], n3) then
                        begin
                          for i := 1 to nocomb do
                          begin
                            xcomb := Tcomb[i];
                            xp := PosicionDeCombustible(PosCiclo, xcomb);
                            if xp > 0 then
                            begin
                              TotalLitros[xp] := xtotallitros[xp];
                            end;
                          end;
                          ApplyTotalLitrosToJSON(PosCiclo,TotalLitros);
                          AgregaLog('R> ' + FormatFloat('###,###,##0.00', TotalLitros[1]) + ' / ' + FormatFloat('###,###,##0.00', TotalLitros[2]) + ' / ' + FormatFloat('###,###,##0.00', TotalLitros[3]));
                          SwTotales := false;
                          SwTotalesLeidos := true;
                          HoraTotales:=Now;
                        end;
                      end;
                    end;
                  end;
                4:
                  if (estatus = 5) and (ModoOpera = 'Normal') then
                  begin // AUTORIZA TANQUE LLENO
                    if not swdeshabil then
                    begin   // no polea los que estan deshabilitados
                      AgregaLog('E> Autoriza: ' + inttoclavenum(PosCiclo, 2));
                      Autoriza(PosCiclo);
                    end;
                  end;
                5:
                  if estatus = 2 then
                  begin                 // LEE VENTA PROCESO
                    if not swdeshabil then
                    begin   // no polea los que estan deshabilitados
                      if TPosCarga[PosCiclo].DigitosGilbarco = 6 then
                      begin
                        AgregaLog('E> Lee Venta Proc(6): ' + inttoclavenum(PosCiclo, 2));
                        if DameVentaProceso6(PosCiclo, Importe) then
                        begin
                          volumen := 0;
                          precio := 0;
                          AgregaLog('R> ' + FormatFloat('###,##0.00', importe));
                        end;
                      end
                      else
                      begin
                        AgregaLog('E> Lee Venta Proc(8): ' + inttoclavenum(PosCiclo, 2));
                        if DameVentaProceso8(PosCiclo, Importe) then
                        begin
                          volumen := 0;
                          precio := 0;
                          AgregaLog('R> ' + FormatFloat('###,##0.00', importe));
                        end;
                      end;
                      ActualizaCampoJSON(PosCiclo, 'Volumen', volumen);
                      ActualizaCampoJSON(PosCiclo, 'Importe', importe);
                      ActualizaCampoJSON(PosCiclo, 'Precio', precio);
                    end;
                  end;
                6:begin
                    ProcesaComandos;
                    swflu:=true; // Inicia despues del primer proceso de comandos
                  end;
                7:
                  begin          // CAMBIA PRECIO
                    if not swdeshabil then
                    begin   // no polea los que estan deshabilitados
                      for xp := 1 to NoComb do
                      begin
                        if Estatus = 1 then
                        begin
                          if TCambioPrecN1[xp] then
                          begin
                            if TPosCarga[PosCiclo].DigitosGilbarco = 6 then
                            begin
                              AgregaLog('E> Cambia Precio(6): ' + inttoclavenum(PosCiclo, 2) + ' - ' + inttoclavenum(xp, 2));
                              if CambiaPrecio6(PosCiclo, xp, 1, TNuevoPrec[xp]) then
                              begin
                                TCambioPrecN1[xp] := false;
                              end;
                            end
                            else
                            begin
                              AgregaLog('E> Cambia Precio(8): ' + inttoclavenum(PosCiclo, 2) + ' - ' + inttoclavenum(xp, 2));
                              if CambiaPrecio8(PosCiclo, xp, 1, TNuevoPrec[xp]) then
                              begin
                                TCambioPrecN1[xp] := false;
                              end;
                            end;
                          end
                          else if TCambioPrecN2[xp] then
                          begin
                            if TPosCarga[PosCiclo].DigitosGilbarco = 6 then
                            begin
                              AgregaLog('E> Cambia Precio(6): ' + inttoclavenum(PosCiclo, 2) + ' - ' + inttoclavenum(xp, 2));
                              if CambiaPrecio6(PosCiclo, xp, 1, TNuevoPrec[xp]) then
                              begin
                                TCambioPrecN2[xp] := false;
                              end;
                            end
                            else
                            begin
                              AgregaLog('E> Cambia Precio(8): ' + inttoclavenum(PosCiclo, 2) + ' - ' + inttoclavenum(xp, 2));
                              if CambiaPrecio8(PosCiclo, xp, 1, TNuevoPrec[xp]) then
                              begin
                                TCambioPrecN2[xp] := false;
                              end;
                            end;
                          end;
                        end;
                      end;
                    end;
                  end;
              end;
            finally
              swespera := false;
            end;
    L01:
            SwPasoBien := true;
            with TPosCarga[PosCiclo] do
            begin
              case estatus of
                2:
                  swcargando := true;
                3:
                  if NumPaso = 1 then
                  begin
                    SwLeeVenta := true;
                    ContLeeVenta := 0;
                    if estatusant <> 3 then
                      swfinventa := true;
                  end;
              end;

              inc(NumPaso);
              if (NumPaso = 2) and (not SwLeeVenta) then
                NumPaso := 3;
              if (NumPaso = 3) then
              begin
                if (swleeventa) and (contleeventa < 3) then
                begin
                  NumPaso := 2;
                  inc(contleeventa);
                end
                else if (not SwTotales) then
                  NumPaso := 4;
              end;
              if (NumPaso = 4) and (estatus <> 5) then
                NumPaso := 5;
              if (NumPaso = 5) and (estatus <> 2) then
                NumPaso := 6;

            //
              if NumPaso >= 8 then
              begin
                AvanzaPosCiclo;
                NumPaso := 1;
                if SwNivelPrecio then
                  NumPaso := 0;
              end;
              AgregaLog('NumPaso=' + IntToStr(NumPaso));
            end;
          end
        else
          posciclo := 1;
      end;
    except
      on e:Exception do begin
        AgregaLog('Excepcion Timer1Timer: '+e.Message);
        GuardarLog(0);
      end;
    end;
  finally
    try
      Responder(TlkJSON.GenerateText(rootJSON));
    except
      on e:Exception do begin
        AgregaLog('Excepcion Timer1Timer Socket: '+e.Message);
        Timer1.Enabled:=False;
        Timer2.Enabled:=True;
      end;
    end;
  end;
end;

function TSQLGReader.DameEstatus(PosCarga: integer): integer;
var
  iStatus: integer;
begin
  iStatus := 0;
  if ((TransmiteComando($00, PosCarga, '')) and (length(sRespuesta) >= 1)) then
    case (HiNibbleChar(sRespuesta[1])) of
      $6, $E:
        iStatus := 1;
      $9, $1:
        iStatus := 2;
      $A, $B, $3:
        iStatus := 3;
      $0:
        iStatus := 0;
      $7:
        iStatus := 5;
      $C, $F:
        iStatus := 8;
      $8:
        iStatus := 9;
    end;
  result := iStatus;
end;

procedure TSQLGReader.EstatusDispensarios;
var
  ss, lin, xestado, xmodo: string;
  xpos, xcomb: integer;
begin
  lin := '';
  xestado := '';
  xmodo := '';
  for xpos := 1 to MaxPosCarga do
    with TPosCarga[xpos] do
    begin
      xmodo := xmodo + ModoOpera[1];
      if not SwDesHabil then
      begin
        case estatus of
          0:
            xestado := xestado + '0'; // Sin Comunicacion
          1:
            xestado := xestado + '1'; // Inactivo (Idle)
          2:
            xestado := xestado + '2'; // Cargando (In Use)
          3, 4:
            if not swcargando then
              xestado := xestado + '3' // Fin de Carga (Used)
            else
              xestado := xestado + '2';
          5:
            xestado := xestado + '5'; // Llamando (Calling) Pistola Levantada
          9:
            xestado := xestado + '9'; // Autorizado
          8:
            xestado := xestado + '8'; // Detenido (Stoped)
        else
          xestado := xestado + '0';
        end;
      end
      else
        xestado := xestado + '7'; // Deshabilitado

      if PosActual > 0 then
      begin
        xcomb := CombustibleEnPosicion(xpos, PosActual);
        CombActual := xcomb;
        MangActual := TMang[PosActual];
      end
      else
      begin
        CombActual := 0;
        MangActual := 0;
      end;

      ActualizaCampoJSON(xpos,'Combustible',CombActual);
      ActualizaCampoJSON(xpos,'Manguera',MangActual);
      ActualizaCampoJSON(xpos, 'Estatus', estatus);

      ss := inttoclavenum(xpos, 2) + '/' + inttostr(xcomb);
      ss := ss + '/' + FormatFloat('###0.##', volumen);
      ss := ss + '/' + FormatFloat('#0.##', precio);
      ss := ss + '/' + FormatFloat('####0.##', importe);
      lin := lin + '#' + ss;
    end;
  EstatusAct := xestado;
  if lin = '' then
    lin := xestado + '#'
  else
    lin := xestado + lin;
  lin := lin + '&' + xmodo;
  if (EstatusAct <> EstatusAnt) then
  begin
    AgregaLog('Estatus Disp: ' + EstatusAct);
    EstatusAnt := EstatusAct;
  end;
end;

procedure TSQLGReader.AvanzaPosCiclo;
begin
  try
    repeat
      inc(PosCiclo);
      if PosCiclo>MaxPosCarga then begin
        EstatusDispensarios;
        PosCiclo:=1;
        inc(StCiclo);
        if StCiclo>2 then
          StCiclo:=0;
      end;
    // Las posiciones con flujo por vehiculo, FLUACT o preset FLU en proceso se consultan en cada vuelta.
    until (stciclo=TPosCarga[PosCiclo].xCiclo)or(TPosCarga[PosCiclo].Estatus>1)or
          (TPosCarga[PosCiclo].PasoPresetVehiculo in pvEnProceso)or
          (TPosCarga[PosCiclo].FluActMang<>0)or
          ((PosFlu=PosCiclo)and(StFlu in [2,12]));
  except
    on e:Exception do begin
      AgregaLog('Error AvanzaPosCiclo: '+e.Message);
      GuardarLog(0);
    end;
  end;
end;

procedure TSQLGReader.pSerialTriggerData(CP: TObject; TriggerHandle: Word);
begin
  if (TriggerHandle = wTriggerEOT) then
    bEndOfText := true
  else
    bLineFeed := true;
end;

procedure TSQLGReader.pSerialTriggerAvail(CP: TObject; Count: Word);
var
  i: integer;
begin
  for i := 1 to Count do
    sRespuesta := sRespuesta + pSerial.GetChar;
  i := length(sRespuesta);
  if ((i >= iBytesEsperados) or (bEndOfText) or (bLineFeed)) then
    bListo := true
  else
    newtimer(etTimeOut, MSecs2Ticks(300));
end;

procedure TSQLGReader.DespliegaMemo4(lin: string);
begin
  AgregaLog('>> ' + lin);
end;

procedure TSQLGReader.FluMin(folio:Integer);
begin
  if Licencia3Ok then
  begin
    try
      AddPeticionJSON(folio, 'True|' + IntToStr(EjecutaComando('FLUMIN')) + '|');
    except
      on e: Exception do
        AddPeticionJSON(folio, 'False|Error FLUMIN: ' + e.Message + '|');
    end;
  end
  else
    AddPeticionJSON(folio, 'False|Licencia CVL7 invalida|');
end;

procedure TSQLGReader.FluStd(folio:Integer; msj: string);
var
  i, xpos: Integer;
  mangueras: string;
  config: TIniFile;
begin
  if Licencia3Ok then
  begin
    try
      if folio>0 then begin
        AgregaLog('TipoClb: ' + TipoClb + ', Mensaje: ' + msj);

        // En TipoClb=5 FLUSTD solo activa el flujo; ConfAdic se actualiza con FLUACT.
        // En TipoClb=8 FLUSTD trae los porcentajes por posicion y manguera.
        if TipoClb[1] = '8' then
        begin
          CargaFlujoBase(msj);
          GuardaFlujoBase;
        end
        else if TipoClb[1] <> '5' then
        begin
          config := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'PDISPENSARIOS.ini');
          try
            config.WriteString('CONF', 'ConfAdic', msj);
          finally
            config.Free;
          end;
          ConfAdic:=msj;
        end;
      end
      else begin
        msj:=ConfAdic;
        AgregaLog('FLUSTD inicio: TipoClb=' + TipoClb + ', ConfAdic=[' + msj + ']');
        if TipoClb[1] = '8' then
        begin
          // Al iniciar se desconoce lo programado en el dispensario
          for xpos := 1 to MaxPosCarga do
          begin
            TPosCarga[xpos].FluActMang := 0;
            for i := 1 to 3 do
              TAplicado8[xpos, i] := -1;
          end;
          NCola8 := 0;
          PosCola8 := 0;
          ICola8 := 0;
        end
        else if TipoClb[1] = '5' then
          // Aplica el porcentaje de ConfAdic para programar su reaplicacion
          for xpos := 1 to MaxPosCarga do
            with TPosCarga[xpos] do
              for i := 1 to 3 do
                if FluActConfigurado[i] then
                begin
                  FluActPendiente[i] := True;
                  FluAct := True;
                end;
      end;

      if TipoClb[1] = '2' then
      begin
        for i := 1 to NoElemStrSep(msj, ';') do
        begin
          xpos := StrToInt(ExtraeElemStrSep(ExtraeElemStrSep(msj, i, ';'), 1, ':'));
          mangueras := ExtraeElemStrSep(ExtraeElemStrSep(msj, i, ';'), 2, ':');
          TAdicf[xpos, 1] := StrToIntDef(ExtraeElemStrSep(mangueras, 1, ','), 0);
          TAdicf[xpos, 2] := StrToIntDef(ExtraeElemStrSep(mangueras, 2, ','), 0);
          TAdicf[xpos, 3] := StrToIntDef(ExtraeElemStrSep(mangueras, 3, ','), 0);
          AgregaLog('Flu1: ' + IntToStr(TAdicf[xpos, 1]) + ', Flu2: ' + IntToStr(TAdicf[xpos, 2]) + ', Flu3: ' + IntToStr(TAdicf[xpos, 3]));
        end;
      end
      else if not (TipoClb[1] in ['5', '8']) then
        for i := 1 to NoElemStrSep(msj, ';') do
          tagx[i] := StrToInt(ExtraeElemStrSep(msj, i, ';'));

      AddPeticionJSON(folio, 'True|' + IntToStr(EjecutaComando('FLUSTD')) + '|')
    except
      on e: Exception do begin
        AgregaLog('Error FLUSTD folio=' + IntToStr(folio) + ': ' + e.Message);
        AddPeticionJSON(folio, 'False|Error FLUSTD: ' + e.Message + '|');
      end;
    end;
  end
  else begin
    AgregaLog('Error FLUSTD folio=' + IntToStr(folio) + ': Licencia CVL7 invalida');
    AddPeticionJSON(folio, 'False|Licencia CVL7 invalida|');
  end;
end;

procedure TSQLGReader.FluAct(folio: Integer; msj: string);
var
  i, j, xpos, porcentaje: Integer;
  elemento, mangueras, valor: string;
begin
  if Licencia3Ok then
  begin
    try
      AgregaLog('TipoClb: ' + TipoClb + ', Mensaje FLUACT: ' + msj);
      if Trim(msj) = '' then
        raise Exception.Create('Favor de indicar posiciones y porcentajes');
      for i := 1 to NoElemStrSep(msj, ';') do
        begin
          elemento := Trim(ExtraeElemStrSep(msj, i, ';'));
          if elemento = '' then Continue;
          xpos := StrToInt(ExtraeElemStrSep(elemento, 1, ':'));
          if (xpos < 1) or (xpos > MaxPosCarga) or (xpos > MaximoDePosiciones) then
            raise Exception.Create('Posicion FLUACT no disponible: ' + IntToStr(xpos));
          mangueras := ExtraeElemStrSep(elemento, 2, ':');
          if (Trim(mangueras) = '') or (NoElemStrSep(mangueras, ',') > 3) then
            raise Exception.Create('FLUACT requiere de 1 a 3 mangueras');
          for j := 1 to 3 do begin
            valor := Trim(ExtraeElemStrSep(mangueras, j, ','));
            if valor <> '' then begin
              porcentaje := StrToIntDef(valor, -1);
              if (Length(valor) <> 1) or (porcentaje < 0) or (porcentaje > 9) then
                raise Exception.Create('Porcentaje FLUACT debe ser un digito de 0 a 9');
            end;
          end;
        end;
      for i := 1 to NoElemStrSep(msj, ';') do
      begin
        elemento := Trim(ExtraeElemStrSep(msj, i, ';'));
        if elemento = '' then Continue;
        xpos := StrToInt(ExtraeElemStrSep(elemento, 1, ':'));
        mangueras := ExtraeElemStrSep(elemento, 2, ':');
        for j := 1 to 3 do begin
          valor := Trim(ExtraeElemStrSep(mangueras, j, ','));
          // Una manguera omitida conserva su porcentaje y cualquier envio pendiente.
          if valor <> '' then begin
            TAdicf[xpos, j] := StrToIntDef(valor, 0);
            // TipoClb=8 calcula sus comandos contra lo aplicado, sin pendientes por manguera
            if TipoClb[1] <> '8' then
              TPosCarga[xpos].FluActPendiente[j] := True;
            TPosCarga[xpos].FluActConfigurado[j] := True;
          end;
        end;
        AgregaLog('Flu1: ' + IntToStr(TAdicf[xpos, 1]) + ', Flu2: ' + IntToStr(TAdicf[xpos, 2]) + ', Flu3: ' + IntToStr(TAdicf[xpos, 3]));
      end;
      if TipoClb[1] in ['5', '8'] then
        GuardaFlujoBase;
      AddPeticionJSON(folio, 'True|' + IntToStr(EjecutaComando('FLUACT')) + '|');
    except
      on e: Exception do begin
        AgregaLog('Error FLUACT: ' + e.Message);
        AddPeticionJSON(folio, 'False|Error FLUACT: ' + e.Message + '|');
      end;
    end;
  end
  else
    AddPeticionJSON(folio, 'False|Licencia CVL7 invalida|');
end;

procedure TSQLGReader.MandaFlujoPos(xpos,
  xvalor: integer);
var xstr : string;
begin
   xstr:='C6 B4 A9 D5 '+inttohex(xpos+224,2)+' E5 E0 '+inttohex(xvalor+224,2)+' FF FF FF FF';
   EjecutaComando('FLU$ '+xstr);
end;

function TSQLGReader.EnviaPresetBomba6x(xNPos: integer;
  rPesos: real): boolean;
var sAmount, sDataBlock : string;
begin
  sAmount:= format('%5.5d',[round(rPesos*GtwDivPresetPesos)]);
  sDataBlock:= #$FF+#$E5+#$F2+#$F4+#$F8+BcdToStr(sAmount)+ #$FB;
  sDataBlock:= sDataBlock + LrcCheckChar(sDataBlock) + #$F0;
  Result := TransmiteComando($20, xNPos, sDataBlock);
end;

procedure TSQLGReader.ClientSocket1Connect(Sender: TObject;
  Socket: TCustomWinSocket);
begin
  conectado:=True;
end;

procedure TSQLGReader.ClientSocket1Disconnect(Sender: TObject;
  Socket: TCustomWinSocket);
begin
  conectado:=False;
  Timer1.Enabled:=False;
  Timer2.Enabled:=True;
end;

procedure TSQLGReader.ActualizaCampoJSON(xpos: Integer; campo: string;
  valor: Variant);
var
  posArr : TlkJSONlist;
  posObj : TlkJSONObject;
  field  : TlkJSONbase;
  i      : Integer;
begin
  try
    if rootJSON = nil then
      AgregaLog('rootJSON is nulo');

    posArr := TlkJSONlist(rootJSON.Field['PosCarga']);
    if posArr = nil then
      AgregaLog('No se encontro "PosCarga" en rootJSON.');

    for i := 0 to posArr.Count - 1 do
    begin
      posObj := TlkJSONObject(posArr.Child[i]);
      if posObj = nil then
        Continue;

      if (posObj.Field['DispenserId'] <> nil) and
         (posObj.Field['DispenserId'].Value = xpos) then
      begin
      end
      else if (posObj.Field['DispenserId'] = nil) and (i + 1 = xpos) then
      begin
      end
      else
        Continue;

      field := posObj.Field[campo];

      if field <> nil then
        field.Value := valor;

      Exit;
    end;

    AgregaLog('DispenserId no encontrado en PosCarga.');
  except
    on e:Exception do begin
      AgregaLog('Error ActualizaCampoJSON: '+e.Message+'|');
      GuardarLog(0);
    end;
  end;
end;

procedure TSQLGReader.AddPeticionJSON(const aFolio: Integer;
  const aResultado: string);
var
  petArr : TlkJSONlist;
  petObj : TlkJSONObject;
begin
  try
    if rootJSON = nil then
      AgregaLog('rootObj es nulo');

    petArr := TlkJSONlist(rootJSON.Field['Peticiones']);

    if petArr = nil then
    begin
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
    on e:Exception do begin
      AgregaLog('Error AddPeticionJSON: '+e.Message+'|');
      GuardarLog(0);
    end;
  end;
end;

procedure TSQLGReader.ApplyTotalLitrosToJSON(const xpos: Integer;
  const TotalLitros: array of Real);
var
  posCargaList : TlkJSONlist;
  hosesList    : TlkJSONlist;
  posObj       : TlkJSONobject;
  hoseObj      : TlkJSONobject;
  totalNode    : TlkJSONbase;
  hoseIdx      : Integer;
  posIndex0    : Integer;
begin
  posCargaList := rootJSON.Field['PosCarga'] as TlkJSONlist;
  if posCargaList = nil then
    Exit;

  posIndex0 := xpos - 1;
  if (posIndex0 < 0) or (posIndex0 >= posCargaList.Count) then
    Exit;

  posObj   := TlkJSONobject(posCargaList.Child[posIndex0]);
  hosesList := posObj.Field['Hoses'] as TlkJSONlist;
  if hosesList = nil then
    Exit;

  for hoseIdx := 0 to hosesList.Count - 1 do
  begin
    if hoseIdx > High(TotalLitros) then
      Break;

    hoseObj := TlkJSONobject(hosesList.Child[hoseIdx]);

    totalNode := hoseObj.Field['Total'];
    if totalNode <> nil then
      totalNode.Value := TotalLitros[hoseIdx];
  end;
end;

procedure TSQLGReader.SetEstadoJSON(const AEstado: Integer);
var
  estadoNode: TlkJSONbase;
begin
  estadoNode := rootJSON.Field['Estado'];

  if Assigned(estadoNode) then
    estadoNode.Value := AEstado
  else
    TlkJSONObject(rootJSON).Add('Estado', TlkJSONnumber.Generate(AEstado));
end;

procedure TSQLGReader.ActivaModoPrepago(folio: Integer; msj: string);
var
  xpos:Integer;
begin
  try
    xpos:=StrToIntDef(msj,-1);
    if xpos=-1 then begin
      AddPeticionJSON(folio, 'False|Favor de indicar correctamente la posicion de carga|');
      Exit;
    end;

    if xpos=0 then begin
      for xpos:=1 to MaxPosCarga do
        TPosCarga[xpos].ModoOpera:='Prepago';
    end
    else if (xpos in [1..maxposcarga]) then
      TPosCarga[xpos].ModoOpera:='Prepago';

    AddPeticionJSON(folio, 'True|');
  except
    on e:Exception do
      AddPeticionJSON(folio, 'False|Excepcion: '+e.Message+'|');
  end;
end;

procedure TSQLGReader.AutorizarVenta(folio: Integer; msj: string);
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
      AddPeticionJSON(folio,'False|Favor de indicar la cantidad que se va a despachar|');
      Exit;
    end;

    posCarga:=ExtraeElemStrSep(msj,1,'|');

    if posCarga='' then begin
      AddPeticionJSON(folio,'False|Favor de indicar la posicion de carga|');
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

    AddPeticionJSON(folio,'True|'+IntToStr(EjecutaComando(cmd+' '+posCarga+' '+cantidad+' '+comb+' '+finv))+'|');
  except
    on e:Exception do
      AddPeticionJSON(folio, 'False|Excepcion: '+e.Message+'|');
  end;
end;

procedure TSQLGReader.Bloquear(folio: Integer; msj: string);
var
  xpos:Integer;
begin
  try
    xpos:=StrToIntDef(msj,-1);

    if xpos<0 then begin
      AddPeticionJSON(folio, 'False|Favor de indicar correctamente la posicion de carga|');
      Exit;
    end;

    if (xpos<=MaximoDePosiciones) then begin
      if xpos=0 then begin
        for xpos:=1 to MaxPosCarga do
          TPosCarga[xpos].SwDesHabil:=True;
        AddPeticionJSON(folio, 'True|');
      end
      else if (xpos in [1..maxposcarga]) then begin
        TPosCarga[xpos].SwDesHabil:=True;
        AddPeticionJSON(folio, 'True|');
      end;
    end
    else AddPeticionJSON(folio, 'False|Posicion no Existe|');
  except
    on e:Exception do
      AddPeticionJSON(folio, 'False|Excepcion: '+e.Message+'|');
  end;
end;

procedure TSQLGReader.DesactivaModoPrepago(folio: Integer; msj: string);
var
  xpos:Integer;
begin
  try
    if PermiteModoNormal then begin
      xpos:=StrToIntDef(msj,-1);
      if xpos=-1 then begin
        AddPeticionJSON(folio, 'False|Favor de indicar correctamente la posicion de carga|');
        Exit;
      end;

      if xpos=0 then begin
        for xpos:=1 to MaxPosCarga do
          TPosCarga[xpos].ModoOpera:='Normal';
      end
      else if (xpos in [1..maxposcarga]) then
        TPosCarga[xpos].ModoOpera:='Normal';
    end;

    AddPeticionJSON(folio, 'True|');
  except
    on e:Exception do
      AddPeticionJSON(folio, 'False|Excepcion: '+e.Message+'|');
  end;
end;

procedure TSQLGReader.Desbloquear(folio: Integer; msj: string);
var
  xpos:Integer;
begin
  try
    xpos:=StrToIntDef(msj,-1);

    if xpos<0 then begin
      AddPeticionJSON(folio, 'False|Favor de indicar correctamente la posicion de carga|');
      Exit;
    end;

    if (xpos<=MaximoDePosiciones) then begin
      if xpos=0 then begin
        for xpos:=1 to MaxPosCarga do
          TPosCarga[xpos].SwDesHabil:=False;
        AddPeticionJSON(folio, 'True|');
      end
      else if (xpos in [1..maxposcarga]) then begin
        TPosCarga[xpos].SwDesHabil:=False;
        AddPeticionJSON(folio, 'True|');
      end;
    end
    else AddPeticionJSON(folio, 'False|Posicion no Existe|');
  except
    on e:Exception do
      AddPeticionJSON(folio, 'False|Excepcion: '+e.Message+'|');
  end;
end;

procedure TSQLGReader.Detener(folio: Integer);
begin
  try
    if estado=-1 then begin
      AddPeticionJSON(folio, 'False|El proceso no se ha iniciado aun|');
      Exit;
    end;

    if not detenido then begin
      pSerial.Open:=False;
      pSerial.Tracing:= tlOff;
      pSerial.Open:= false;
      pSerial.DTR:= false;
      pSerial.RTS:= false;
      Timer1.Enabled:=False;
      Timer2.Enabled:=True;
      detenido:=True;
      estado:=0;
      SetEstadoJSON(estado);
      AddPeticionJSON(folio, 'True|');
    end
    else
      AddPeticionJSON(folio, 'False|El proceso ya habia sido detenido|');
  except
    on e:Exception do
      AddPeticionJSON(folio, 'False|'+e.Message+'|');
  end;
end;

procedure TSQLGReader.DetenerVenta(folio: Integer; msj: string);
begin
  try
    if StrToIntDef(msj,-1)=-1 then begin
      AddPeticionJSON(folio, 'False|Favor de indicar correctamente la posicion de carga|');
      Exit;
    end;

    AddPeticionJSON(folio, 'True|'+IntToStr(EjecutaComando('DVC '+msj))+'|');
  except
    on e:Exception do
      AddPeticionJSON(folio, 'False|Excepcion: '+e.Message+'|');
  end;
end;

procedure TSQLGReader.FinVenta(folio: Integer; msj: string);
begin
  try
    if StrToIntDef(msj,-1)=-1 then begin
      AddPeticionJSON(folio, 'False|Favor de indicar correctamente la posicion de carga|');
      Exit;
    end;

    AddPeticionJSON(folio, 'True|'+IntToStr(EjecutaComando('FINV '+msj))+'|');
  except
    on e:Exception do
      AddPeticionJSON(folio, 'False|Excepcion: '+e.Message+'|');
  end;
end;

procedure TSQLGReader.Inicializar(folio: Integer; msj: string);
var
  js: TlkJSONBase;
  consolas,dispensarios,productos: TlkJSONbase;
  i,productID: Integer;
  datosPuerto,json,variables,variable,resultado:string;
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

    resultado:=IniciaPSerial(datosPuerto);

    if resultado<>'' then begin
      AddPeticionJSON(folio, resultado);
      Exit;
    end;

    dispensarios := js.Field['Dispensers'];

    DecimalesGilbarco:=2;
    GtwDivPresetLts:=100;
    GtwDivPresetPesos:=100;
    GtwDivPrecio:=100;
    GtwDivImporte:=100;
    GtwDivLitros:=100;
    GtwDivTotLts:=100;
    GtwDivTotImporte:=100;
    GtwTimeout:=1000;
    GtwTiempoCmnd:=100;

    for i:=1 to NoElemStrEnter(variables) do begin
      variable:=ExtraeElemStrEnter(variables,i);
      if UpperCase(ExtraeElemStrSep(variable,1,'='))='DECIMALESGILBARCO' then
        DecimalesGilbarco:=StrToInt(ExtraeElemStrSep(variable,2,'='))
      else if UpperCase(ExtraeElemStrSep(variable,1,'='))='GTWDIVPRESETLTS' then
        GtwDivPresetLts:=StrToIntDef(ExtraeElemStrSep(variable,2,'='),100)
      else if UpperCase(ExtraeElemStrSep(variable,1,'='))='GTWDIVPRESETPESOS' then
        GtwDivPresetPesos:=StrToIntDef(ExtraeElemStrSep(variable,2,'='),100)
      else if UpperCase(ExtraeElemStrSep(variable,1,'='))='GTWDIVPRECIO' then
        GtwDivPrecio:=StrToIntDef(ExtraeElemStrSep(variable,2,'='),100)
      else if UpperCase(ExtraeElemStrSep(variable,1,'='))='GTWDIVIMPORTE' then
        GtwDivImporte:=StrToIntDef(ExtraeElemStrSep(variable,2,'='),100)
      else if UpperCase(ExtraeElemStrSep(variable,1,'='))='GTWDIVLITROS' then
        GtwDivLitros:=StrToIntDef(ExtraeElemStrSep(variable,2,'='),100)
      else if UpperCase(ExtraeElemStrSep(variable,1,'='))='GTWDIVTOTLTS' then
        GtwDivTotLts:=StrToIntDef(ExtraeElemStrSep(variable,2,'='),100)
      else if UpperCase(ExtraeElemStrSep(variable,1,'='))='GTWDIVTOTIMPORTE' then
        GtwDivTotImporte:=StrToIntDef(ExtraeElemStrSep(variable,2,'='),100)
      else if UpperCase(ExtraeElemStrSep(variable,1,'='))='GTWTIMEOUT' then
        GtwTimeout:=StrToIntDef(ExtraeElemStrSep(variable,2,'='),1000)
      else if UpperCase(ExtraeElemStrSep(variable,1,'='))='GTWTIEMPOCMND' then
        GtwTiempoCmnd:=StrToIntDef(ExtraeElemStrSep(variable,2,'='),100);
    end;

    resultado:=AgregaPosCarga(dispensarios);

    if resultado<>'' then begin
      AddPeticionJSON(folio, resultado);
      Exit;
    end;

    productos := js.Field['Products'];

    for i:=0 to productos.Count-1 do begin
      productID:=productos.Child[i].Field['ProductId'].Value;
      if productos.Child[i].Field['Price'].Value<0 then begin
        resultado:='False|El precio '+IntToStr(productID)+' es incorrecto|';
        AddPeticionJSON(folio, resultado);
        Exit;
      end;
      LPrecios[productID]:=productos.Child[i].Field['Price'].Value;
    end;

    PreciosInicio:=False;
    estado:=0;
    SetEstadoJSON(estado);
    AddPeticionJSON(folio, 'True|');
  except
    on e:Exception do begin
      AgregaLog('False|Excepcion: '+e.Message+'|');
      GuardarLog(0);
      if folio>0 then
        AddPeticionJSON(folio, 'False|Excepcion: '+e.Message+'|');
    end;
  end;
end;

procedure TSQLGReader.LiberaInicializacion;
var
  i:Integer;
begin
  // Detiene el sondeo, cierra el puerto y deja el servicio como no inicializado
  Timer1.Enabled:=False;
  if pSerial.Open then begin
    pSerial.Open:=False;
    pSerial.Tracing:=tlOff;
    pSerial.DTR:=False;
    pSerial.RTS:=False;
  end;
  Transmitiendo:=False;
  for i:=1 to 200 do begin
    TabCmnd[i].SwActivo:=False;
    TabCmnd[i].SwResp:=False;
  end;
  CmndNuevo:=False;
  for i:=1 to 4 do
    LPrecios[i]:=0;
  detenido:=True;
  estado:=-1;
  SetEstadoJSON(estado);
  Timer2.Enabled:=True;
end;

procedure TSQLGReader.IniciaPrecios(folio: Integer; msj: string);
var
  ss:string;
  precioComb:Double;
  xpos,i:Integer;
begin
  try
    if EjecutaComando('CPREC '+msj)>0 then
      AddPeticionJSON(folio, 'True|')
    else
      AddPeticionJSON(folio, 'False|No fue posible aplicar comando de cambio de precios|');
  except
    on e:Exception do
      AddPeticionJSON(folio, 'False|Excepcion: '+e.Message+'|');
  end;
end;

procedure TSQLGReader.Iniciar(folio: Integer);
var
  xpos: Integer;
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
//          AddPeticionJSON(folio, 'False|Llave de seguridad HASP no valida: '+haspMessage+'|');
//          GuardarLog(0);
//          Exit;
//        end;
//      except
//        on e:Exception do begin
//          AgregaLog('HASP: error al verificar llave: '+e.Message);
//          GuardarLog(0);
//          AddPeticionJSON(folio, 'False|Error al verificar llave HASP: '+e.Message+'|');
//          Exit;
//        end;
//      end;
//    end
//    else begin
//      AgregaLog('HASP: SentinelKey no configurado en .ini');
//      AddPeticionJSON(folio, 'False|SentinelKey no configurado en .ini|');
//      Exit;
//    end;

    if (not pSerial.Open) then begin
      if (estado=-1) then begin
        AddPeticionJSON(folio, 'False|No se han recibido los parametros de inicializacion|');
        Exit;
      end
      else if detenido then
        pSerial.Open:=True;
    end;

    wTriggerEOT:= pSerial.AddDataTrigger(#$F0,true);
    wTriggerLF:= pSerial.AddDataTrigger(#$8A,true);

    // Un Run repetido durante la operacion no reactiva la revision.
    if detenido then
      for xpos := 1 to MaxPosCarga do
        TPosCarga[xpos].SwRevisaAutorizadoRun :=
          (TPosCarga[xpos].NoComb > 0) and (not TPosCarga[xpos].SwDesHabil);

    detenido:=False;
    estado:=1;
    numPaso:=0;
    SwPasoBien:=true;
    PosCiclo:=1;
    swespera:=False;
    StCiclo:=0;
    Timer1.Enabled:=True;
    Timer2.Enabled:=False;
    SetEstadoJSON(estado);
    if (TipoClb[1] in ['5', '8']) or (ConfAdic<>'') then
      FluStd(0, ConfAdic);
    AddPeticionJSON(folio, 'True|');      
  except
    on e:Exception do begin
      AgregaLog('Excepcion Iniciar: '+e.Message+'|');
      GuardarLog(0);
      if folio>0 then
        AddPeticionJSON(folio, 'False|Excepcion: '+e.Message+'|');
    end;
  end;
end;

procedure TSQLGReader.ObtenerLog(folio, r: Integer);
var
  i:Integer;
  log:string;
begin
  if r=0 then begin
    AddPeticionJSON(folio, 'False|No se indico el numero de registros|');
    Exit;
  end;

  if ListaLog.Count<1 then begin
    AddPeticionJSON(folio, 'False|No hay registros en el log|');
    Exit;
  end;

  i:=ListaLog.Count-(r+1);
  if i<1 then i:=0;

  log:='True|';

  for i:=i to ListaLog.Count-1 do
    log:=log+ListaLog[i]+'|';

  AddPeticionJSON(folio, log);
end;

procedure TSQLGReader.ObtenerLogPetRes(folio, r: Integer);
var
  i:Integer;
  log:string;
begin
  if r=0 then begin
    AddPeticionJSON(folio, 'False|No se indico el numero de registros|');
    Exit;
  end;

  if ListaLogPetRes.Count<1 then begin
    AddPeticionJSON(folio, 'False|No hay registros en el log de peticiones|');
    Exit;
  end;

  i:=ListaLogPetRes.Count-(r+1);
  if i<1 then i:=0;

  log:='True|';

  for i:=i to ListaLogPetRes.Count-1 do
    log:=log+ListaLogPetRes[i]+'|';

  AddPeticionJSON(folio, log);
end;

procedure TSQLGReader.ReanudarVenta(folio: Integer; msj: string);
begin
  try
    if StrToIntDef(msj,-1)=-1 then begin
      AddPeticionJSON(folio, 'False|Favor de indicar correctamente la posicion de carga|');
      Exit;
    end;

    AddPeticionJSON(folio, 'True|'+IntToStr(EjecutaComando('REANUDAR '+msj))+'|');
  except
    on e:Exception do
      AddPeticionJSON(folio, 'False|Excepcion: '+e.Message+'|');
  end;
end;

procedure TSQLGReader.RespuestaComando(folio: Integer; msj: string);
var
  resp:string;
begin
  try
    if StrToIntDef(msj,-1)=-1 then begin
      AddPeticionJSON(folio, 'False|Favor de indicar correctamente el numero de folio de comando|');
      Exit;
    end;

    resp:=ResultadoComando(StrToInt(msj));

    if (UpperCase(Copy(resp,1,2))='OK') then begin
      if Length(resp)>2 then
        resp:=copy(resp,3,Length(resp)-2)
      else
        resp:='';
      AddPeticionJSON(folio, 'True|'+resp);
    end
    else
      AddPeticionJSON(folio, 'False|'+resp+'|');
  except
    on e:Exception do
      AddPeticionJSON(folio, 'False|Excepcion: '+e.Message+'|');
  end;
end;

procedure TSQLGReader.Shutdown(folio: Integer);
var
  detenido:Boolean;
begin
  if estado>0 then begin
    if folio>0 then
      AddPeticionJSON(folio, 'False|El servicio esta en proceso, no fue posible detenerlo|')
  end
  else begin
    if folio>0 then
      AddPeticionJSON(folio, 'True|');
    ServiceThread.Terminate;
  end;
end;

procedure TSQLGReader.Terminar(folio: Integer);
begin
  if estado>0 then begin
    if folio>0 then
      AddPeticionJSON(folio, 'False|El servicio no esta detenido, no es posible terminar la comunicacion|')
  end
  else begin
    Timer1.Enabled:=False;
    Timer2.Enabled:=False;
    pSerial.Open:=False;
    LPrecios[1]:=0;
    LPrecios[2]:=0;
    LPrecios[3]:=0;
    LPrecios[4]:=0;
    estado:=-1;
    SetEstadoJSON(estado);
    if folio>0 then
      AddPeticionJSON(folio, 'True|');
  end;
end;

// Guarda la hora del ultimo FLUSTD o FLUACT aplicado
procedure TSQLGReader.RegistraUltimoFlujo(const comando, respuesta: string);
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

procedure TSQLGReader.GuardarLog(folio: Integer);
begin
  try
    horaLog:=Now;
    AgregaLog(InfoVersionModulo('UIGASGILBARCO'));
    AgregaLog('Fecha y hora de arranque: '+FechaHoraExtToStr(HoraArranque));
    if HoraUltimoFlujo > 0 then
      AgregaLog('Ultimo ' + UltimoFlujo + ': ' + FormatDateTime('dd/mm/yyyy hh:nn:ss', HoraUltimoFlujo))
    else
      AgregaLog('Ultimo FLUSTD/FLUACT: Sin aplicar');
    ListaLog.SaveToFile(rutaLog+'\LogDisp'+FiltraStrNum(FechaHoraToStr(Now))+'.txt');
    GuardarLogPetRes(0);
    if folio>0 then
      AddPeticionJSON(folio, 'True|'+rutaLog+'\LogDisp'+FiltraStrNum(FechaHoraToStr(Now))+'.txt|');
  except
    on e:Exception do if folio>0 then
      AddPeticionJSON(folio, 'False|Excepcion: '+e.Message+'|');
  end;
end;

procedure TSQLGReader.GuardarLogPetRes(folio: Integer);
begin
  try
    AgregaLogPetRes(InfoVersionModulo('UIGASGILBARCO'));
    AgregaLogPetRes('Fecha y hora de arranque: '+FechaHoraExtToStr(HoraArranque));
    ListaLogPetRes.SaveToFile(rutaLog+'\LogDispPetRes'+FiltraStrNum(FechaHoraToStr(Now))+'.txt');
    if folio>0 then
      AddPeticionJSON(folio,'True|');
  except
    on e:Exception do begin
      AgregaLog('False|Excepcion: '+e.Message+'|');
      GuardarLog(0);
      if folio>0 then
        AddPeticionJSON(folio, 'False|Excepcion: '+e.Message+'|');
    end;
  end;
end;

procedure TSQLGReader.TotalesBomba(folio: Integer; msj: string);
var
  xpos,xfolioCmnd,i:Integer;
  valor:string;
begin
  try
    xpos:=StrToIntDef(msj,-1);
    if xpos<1 then begin
      AddPeticionJSON(folio, 'False|Favor de indicar correctamente la posicion de carga|');
      Exit;
    end;

    xfolioCmnd:=EjecutaComando('TOTAL'+' '+IntToStr(xpos));

    // Sin despacho desde la ultima lectura, el comando se resuelve con los totales en memoria
    if (xfolioCmnd > 0) and (xpos <= MaxPosCarga) and (TPosCarga[xpos].Estatus = 1) and (TPosCarga[xpos].SwTotalesLeidos) then
    begin
      for i := 1 to 200 do
        if (TabCmnd[i].SwActivo) and (TabCmnd[i].folio = xfolioCmnd) then
        begin
          with TPosCarga[xpos] do
            TabCmnd[i].Respuesta := 'OK' + FormatFloat('0.000', ToTalLitros[1]) + '|' + FormatoMoneda(ToTalLitros[1] * LPrecios[TComb[1]]) + '|' + FormatFloat('0.000', ToTalLitros[2]) + '|' + FormatoMoneda(ToTalLitros[2] * LPrecios[TComb[2]]) + '|' + FormatFloat('0.000', ToTalLitros[3]) + '|' + FormatoMoneda(ToTalLitros[3] * LPrecios[TComb[3]]) + '|';
          TabCmnd[i].SwNuevo := false;
          TabCmnd[i].SwResp := true;
          AgregaLog(LlenaStr(TabCmnd[i].Comando, 'I', 40, ' ') + ' Respuesta: ' + TabCmnd[i].Respuesta);
          Break;
        end;
    end;

    valor:=IfThen(xfolioCmnd>0, 'True', 'False');

    AddPeticionJSON(folio, valor+'|0|0|0|0|0|0|'+IntToStr(xfolioCmnd)+'|')
  except
    on e:Exception do
      AddPeticionJSON(folio, 'False|Excepcion: '+e.Message+'|');
  end;
end;

procedure TSQLGReader.Login(folio: Integer; mensaje: string);
var
  usuario,password:string;
begin
  usuario:=ExtraeElemStrSep(mensaje,1,'|');
  password:=ExtraeElemStrSep(mensaje,2,'|');
  if MD5(usuario+'|'+FormatDateTime('yyyy-mm-dd',Date)+'T'+FormatDateTime('hh:nn',Now))<>password then
    AddPeticionJSON(folio, 'False|Password invalido|')
  else begin
    Token:=MD5(usuario+'|'+FormatDateTime('yyyy-mm-dd',Date)+'T'+FormatDateTime('hh:nn',Now));
    AddPeticionJSON(folio, 'True|'+Token+'|')
  end;
end;

procedure TSQLGReader.Logout(folio: Integer);
begin
  Token:='';
  AddPeticionJSON(folio, 'True|')
end;

procedure TSQLGReader.ClientSocket1Read(Sender: TObject;
  Socket: TCustomWinSocket);
var
  mensaje, comando, checksum, parametro: string;
  i,folio: Integer;
  chks_valido: Boolean;
  metodoEnum: TMetodos;
begin
  try
    mensaje := Socket.ReceiveText;
    if mensaje<>'' then begin
      AgregaLogPetRes('R '+mensaje);

      if StrToIntDef(mensaje, -99) in [0, 1] then
      begin
        if Licencia3Ok then
        begin
          pSerial.Open := mensaje = '1';
          Socket.SendText('1');
        end
        else
          Socket.SendText('False|Licencia CVL7 invalida|');
        Exit;
      end;

      folio:=StrToIntDef(ExtraeElemStrSep(mensaje,1,'|'),0);

      comando:=UpperCase(ExtraeElemStrSep(mensaje,3,'|'));

      if NoElemStrSep(mensaje,'|')>3 then begin
        for i:=4 to NoElemStrSep(mensaje,'|') do
          parametro:=parametro+ExtraeElemStrSep(mensaje,i,'|')+'|';

        if parametro[Length(parametro)]='|' then
          Delete(parametro,Length(parametro),1);
      end;

      metodoEnum := TMetodos(GetEnumValue(TypeInfo(TMetodos), comando+'_e'));

      case metodoEnum of

        INITIALIZE_e:
          Inicializar(folio,parametro);

        PARAMETERS_e:
          AddPeticionJSON(folio, 'True|');

        PRICES_e:
          IniciaPrecios(folio, parametro);

        AUTHORIZE_e:
          AutorizarVenta(folio, parametro);

        STOP_e:
          DetenerVenta(folio, parametro);

        START_e:
          ReanudarVenta(folio, parametro);

        SELFSERVICE_e:
          ActivaModoPrepago(folio, parametro);

        FULLSERVICE_e:
          DesactivaModoPrepago(folio, parametro);

        BLOCK_e:
          Bloquear(folio, parametro);

        UNBLOCK_e:
          Desbloquear(folio, parametro);

        PAYMENT_e:
          FinVenta(folio, parametro);

        TOTALS_e:
          TotalesBomba(folio, parametro);

        HALT_e:
          Detener(folio);

        RUN_e:
          Iniciar(folio);

        SHUTDOWN_e:
          Shutdown(folio);

        TERMINATE_e:
          Terminar(folio);

        LOGIN_e:
          Login(folio,parametro);

        LOGOUT_e:
          Logout(folio);

        TRACE_e:
          GuardarLog(folio);

        SAVELOGREQ_e:
          GuardarLogPetRes(folio);

        RESPCMND_e:
          RespuestaComando(folio, parametro);

        LOG_e:
          ObtenerLog(folio, StrToIntDef(parametro, 0));

        LOGREQ_e:
          ObtenerLogPetRes(folio, StrToIntDef(parametro, 0));

        EJECCMND_e:
          EjecutaComando(parametro, folio);

        FLUSTD_e:
          FluStd(folio, parametro);

        FLUMIN_e:
          Flumin(folio);

        FLUACT_e:
          FluAct(folio, parametro);
      end;
      socketResponse:=Socket;
    end;
  except
    on e: Exception do
    begin
      AgregaLogPetRes('Error ClientSocket1Read: ' + e.Message);
      GuardarLog(0);
    end;
  end;
end;

procedure TSQLGReader.Timer2Timer(Sender: TObject);
var
  i: Integer;
  json: string;
begin
  try
    try
      Timer2.Enabled := False;
      if not conectado then
      begin
        ClientSocket1.Active := True;
        for i := 0 to 100 do
        begin
          Sleep(10);
          if conectado then
            Break;
        end;
        if not conectado then
          Exit;
      end;

      if not respJson then
        Responder('PING')
      else
        Responder(TlkJSON.GenerateText(rootJSON));

      if estado > 0 then
      begin
        Timer2.Enabled := False;
        Timer1.Enabled := True;
      end;
    except
      on e: Exception do
      begin
        AgregaLog('Error Timer2Timer: ' + e.Message);
        GuardarLog(0);
      end;
    end;
  finally
    Timer2.Enabled := (not conectado) or (estado<=0);
  end;
end;

end.

