function varargout = serial_GUI(varargin)
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @serial_GUI_OpeningFcn, ...
                   'gui_OutputFcn',  @serial_GUI_OutputFcn, ...
                   'gui_LayoutFcn',  [] , ...
                   'gui_Callback',   []);
if nargin && ischar(varargin{1})
    gui_State.gui_Callback = str2func(varargin{1});
end
if nargout
    [varargout{1:nargout}] = gui_mainfcn(gui_State, varargin{:});
else
    gui_mainfcn(gui_State, varargin{:});
end
end 

% ================= Başlangıç foksiyonu =================
function serial_GUI_OpeningFcn(hObject, eventdata, handles, varargin)
ports = ["COM1", "COM3", "COM4", "COM5", "COM6", "COM7"];
if isempty(ports)
    portData = {'Select a port'};
else
    portData = [{'Select a port'}; cellstr(ports(:))];
end
set(handles.portList,    'String', portData);
set(handles.portList,    'Value',  min(2, length(portData)));
set(handles.history_box, 'String', cell(1));

set(handles.bilek_yukari_rbtn, 'Value', 1);  % Varsayılan: Bilek Aşağı
set(handles.alert_btn, 'BackgroundColor', [0.94 0.94 0.94]);  % varsayılan gri
 
handles.dc_hiz = 50;  
handles.otomasyon_adimlari = []; 
handles.gecerli_adim = 1;        
handles.otomasyon_aktif = false; 

try set(handles.otomasyon_listbox, 'String', {}); catch; end
try set(handles.listbox3, 'String', {}); catch; end

set(handles.rxButton, 'Enable', 'Off');
set(handles.Home_btn, 'Enable', 'Off');
set(handles.btn_ileri,   'Enable', 'Off');
set(handles.btn_geri,    'Enable', 'Off');
set(handles.btn_sol,     'Enable', 'Off');
set(handles.btn_sag,     'Enable', 'Off');
set(handles.btn_dur,     'Enable', 'Off');
set(handles.hiz_slider,  'Enable', 'Off');
 
set(handles.adim_kaydet_btn, 'Enable', 'Off');
set(handles.baslat_btn,      'Enable', 'Off');
set(handles.dur_btn,         'Enable', 'Off');
set(handles.sifirla_btn,     'Enable', 'Off');
try set(handles.otomasyon_hiz_slider, 'Min', 1, 'Max', 100, 'Value', 50, 'SliderStep', [1/99, 10/99], 'Enable', 'Off'); catch; end

sliderlar = [handles.M1_slider, handles.M2_slider, handles.M3_slider, handles.M4_slider, handles.M5_slider];
for i = 1:length(sliderlar)
    set(sliderlar(i), 'Min', 0, 'Max', 180, 'Value', 0, 'SliderStep', [1/180, 10/180], 'Enable', 'Off');
end
set(handles.hiz_slider, 'Min', 1, 'Max', 99, 'Value', 50, 'SliderStep', [1/98, 10/98]);
 
% --- Konum (X,Y,Z) Panel Başlangıç Ayarları ---
try
    set(handles.X_slider, 'Min', -30, 'Max', 30, 'Value', 12, 'SliderStep', [1/60, 5/60], 'Enable', 'Off');
    set(handles.Y_slider, 'Min', -30, 'Max', 30, 'Value', 12, 'SliderStep', [1/60, 5/60], 'Enable', 'Off');
    set(handles.Z_slider, 'Min', -30, 'Max', 30, 'Value', 0,  'SliderStep', [1/60, 5/60], 'Enable', 'Off');
    set(handles.X_input, 'String', '12');
    set(handles.Y_input, 'String', '12');
    set(handles.Z_input, 'String', '0');
    set(handles.konum_gonder_btn, 'Enable', 'Off');
    set(handles.konum_txt, 'String', 'Bağlantı Bekleniyor...');
catch
end

handles.output = hObject;
guidata(hObject, handles);
end 

% ================= OUTPUT =================
function varargout = serial_GUI_OutputFcn(hObject, eventdata, handles)
varargout{1} = handles.output;
end 

% ================= BAĞLANTI (CONNECT) BUTONU =================
function connectButton_Callback(hObject, eventdata, handles)
if strcmp(get(hObject,'String'),'Connect')
    serPortn = get(handles.portList, 'Value');
    if serPortn == 1
        errordlg('Geçerli bir COM port seç.');
        return;
    end
    serList  = get(handles.portList, 'String');
    serPort  = serList{serPortn};
    baudRate = str2double(get(handles.baudRateText, 'String'));
    if isnan(baudRate)
        errordlg('Geçerli baud rate gir.');
        return;
    end
    try
        handles.serConn = serialport(serPort, baudRate, "Timeout", 5);
        flush(handles.serConn);
        handles.dc_hiz = 50;
        
        set(handles.Tx_send,   'Enable', 'On');
        set(handles.rxButton,  'Enable', 'On');
        set(handles.Home_btn,  'Enable', 'On');
        set(handles.M1_slider, 'Enable', 'On');
        set(handles.M2_slider, 'Enable', 'On');
        set(handles.M3_slider, 'Enable', 'On');
        set(handles.M4_slider, 'Enable', 'On');
        set(handles.M5_slider, 'Enable', 'On');
        
        set(handles.adim_kaydet_btn, 'Enable', 'On');
        set(handles.baslat_btn,      'Enable', 'On');
        set(handles.dur_btn,         'Enable', 'On');
        set(handles.sifirla_btn,     'Enable', 'On');
        try set(handles.otomasyon_hiz_slider, 'Enable', 'On'); catch; end
        
        try 
            set(handles.X_slider, 'Enable', 'On');
            set(handles.Y_slider, 'Enable', 'On');
            set(handles.Z_slider, 'Enable', 'On');
            set(handles.konum_gonder_btn, 'Enable', 'On');
            set(handles.konum_txt, 'String', 'Sistem Hazır.');
        catch
        end

        set(handles.btn_ileri,  'Enable', 'Inactive', 'ButtonDownFcn', @(src,evt) basili_tut_basladi(src, guidata(src), 'F'));
        set(handles.btn_geri,   'Enable', 'Inactive', 'ButtonDownFcn', @(src,evt) basili_tut_basladi(src, guidata(src), 'R'));
        set(handles.btn_sol,    'Enable', 'Inactive', 'ButtonDownFcn', @(src,evt) basili_tut_basladi(src, guidata(src), 'L'));
        set(handles.btn_sag,    'Enable', 'Inactive', 'ButtonDownFcn', @(src,evt) basili_tut_basladi(src, guidata(src), 'G'));
        set(handles.btn_dur,    'Enable', 'On'); 
        set(handles.hiz_slider, 'Enable', 'On');
        
        set(gcf, 'WindowButtonUpFcn', @(src,evt) AnaPencere_FareBirakildi(src, guidata(src)));
        set(gcf, 'WindowKeyPressFcn', @(src,evt) AnaPencere_KlavyeBasildi(src, evt, guidata(src)));
        set(gcf, 'WindowKeyReleaseFcn', @(src,evt) AnaPencere_KlavyeBirakildi(src, evt, guidata(src)));
        
        set(hObject, 'String', 'Disconnect');
        guidata(hObject, handles);
        
        Home_btn_Callback(handles.Home_btn, [], handles);
        
    catch e
        errordlg(['Bağlantı hatası: ' e.message]);
        return;
    end
else
    try
        if isfield(handles, 'serConn')
            delete(handles.serConn);
            handles = rmfield(handles, 'serConn');
        end
    catch
    end
    
    set(handles.Tx_send, 'Enable', 'Off'); set(handles.rxButton, 'Enable', 'Off');
    set(handles.Home_btn, 'Enable', 'Off'); set(handles.adim_kaydet_btn, 'Enable', 'Off');
    set(handles.baslat_btn, 'Enable', 'Off'); set(handles.dur_btn, 'Enable', 'Off');
    set(handles.sifirla_btn, 'Enable', 'Off'); set(handles.btn_dur, 'Enable', 'Off');
    set(handles.hiz_slider, 'Enable', 'Off');
    try set(handles.otomasyon_hiz_slider, 'Enable', 'Off'); catch; end
    
    try 
        set(handles.X_slider, 'Enable', 'Off'); set(handles.Y_slider, 'Enable', 'Off');
        set(handles.Z_slider, 'Enable', 'Off'); set(handles.konum_gonder_btn, 'Enable', 'Off');
    catch
    end

    sliderlar = [handles.M1_slider, handles.M2_slider, handles.M3_slider, handles.M4_slider, handles.M5_slider];
    for i = 1:length(sliderlar)
        set(sliderlar(i), 'Enable', 'Off');
    end
    
    set(handles.btn_ileri, 'Enable', 'Off', 'ButtonDownFcn', '');
    set(handles.btn_geri,  'Enable', 'Off', 'ButtonDownFcn', '');
    set(handles.btn_sol,   'Enable', 'Off', 'ButtonDownFcn', '');
    set(handles.btn_sag,   'Enable', 'Off', 'ButtonDownFcn', '');
    
    set(gcf, 'WindowButtonUpFcn', '');
    set(gcf, 'WindowKeyPressFcn', '');
    set(gcf, 'WindowKeyReleaseFcn', '');
    
    set(hObject, 'String', 'Connect');
    guidata(hObject, handles);
end
end 

% ================= kapatma  =================
function figure1_CloseRequestFcn(hObject, eventdata, handles)
try
    if isfield(handles, 'serConn')
        delete(handles.serConn);
    end
catch
end
delete(hObject);
end 

% ================= MOTOR GÖNDERİMİ =================
function rxButton_Callback(hObject, eventdata, handles)
try
    if isfield(handles,'serConn')
        derece_M1 = str2double(get(handles.M1_input, 'String'));
        derece_M2 = str2double(get(handles.M2_input, 'String'));
        derece_M3 = str2double(get(handles.M3_input, 'String'));
        derece_M4 = str2double(get(handles.M4_input, 'String'));
        derece_M5 = str2double(get(handles.M5_input, 'String'));
        
        if any(isnan([derece_M1, derece_M2, derece_M3, derece_M4, derece_M5]))
            return; 
        end
        
        [M1_high, M1_low] = servo_pwm_hesapla(derece_M1, 96, 542);
        [M2_high, M2_low] = servo_pwm_hesapla(derece_M2, 100, 500);
        [M3_high, M3_low] = servo_pwm_hesapla(derece_M3, 96, 542);
        [M4_high, M4_low] = servo_pwm_hesapla(derece_M4, 96, 542);
        [M5_high, M5_low] = servo_pwm_hesapla(derece_M5, 269, 542);
        
        veri_paketi = [uint8(255), M1_high, M1_low, M2_high, M2_low, ...
                       M3_high, M3_low, M4_high, M4_low, M5_high, M5_low];
        write(handles.serConn, veri_paketi, 'uint8');
    end
catch e
    disp(['Gönderim Hatası: ', e.message]);
end
end 

function Home_btn_Callback(hObject, eventdata, handles)
home_degerleri = [0, 70, 0, 0, 80];
set(handles.M1_input, 'String', num2str(home_degerleri(1)));
set(handles.M2_input, 'String', num2str(home_degerleri(2)));
set(handles.M3_input, 'String', num2str(home_degerleri(3)));
set(handles.M4_input, 'String', num2str(home_degerleri(4)));
set(handles.M5_input, 'String', num2str(home_degerleri(5)));
set(handles.M1_slider, 'Value', home_degerleri(1));
set(handles.M2_slider, 'Value', home_degerleri(2));
set(handles.M3_slider, 'Value', home_degerleri(3));
set(handles.M4_slider, 'Value', home_degerleri(4));
set(handles.M5_slider, 'Value', home_degerleri(5));
rxButton_Callback(handles.rxButton, eventdata, handles);
end 

function [high, low] = servo_pwm_hesapla(derece, alt_deger, ust_deger)
if derece < 0,   derece = 0;   end
if derece > 180, derece = 180; end
pwm_degeri = round(alt_deger + (derece / 180) * (ust_deger - alt_deger));
high = uint8(bitshift(pwm_degeri, -8));
low  = uint8(bitand(pwm_degeri, 255));
end 

function [theta_out, gecerli] = aci_kontrol(theta, tolerans)
    gecerli = true;
    if theta > 180
        if theta <= 180 + tolerans
            theta_out = 180;      % 180-195 arası -> 180'e çek, sorun yok
        else
            theta_out = theta;
            gecerli = false;      % 195'ten fazla -> geçersiz
        end
    elseif theta < 0
        if theta >= -tolerans
            theta_out = 0;        % -15 ile 0 arası -> 0'a çek, sorun yok
        else
            theta_out = theta;
            gecerli = false;      % -15'ten daha küçük -> geçersiz
        end
    else
        theta_out = theta;        % zaten sınır içinde
    end
end


% --- MOTOR SENKRONİZASYONLARI ---
function M1_slider_Callback(hObject, eventdata, handles)
val = round(get(hObject, 'Value')); set(handles.M1_input, 'String', num2str(val)); rxButton_Callback(handles.rxButton, [], handles);
end
function M1_input_Callback(hObject, eventdata, handles)
val = str2double(get(hObject, 'String')); if isnan(val) || val < 0 || val > 180, val = 0; set(hObject, 'String', '0'); end
set(handles.M1_slider, 'Value', val); 
end

function M2_slider_Callback(hObject, eventdata, handles)
val = round(get(hObject, 'Value')); set(handles.M2_input, 'String', num2str(val)); rxButton_Callback(handles.rxButton, [], handles);
end
function M2_input_Callback(hObject, eventdata, handles)
val = str2double(get(hObject, 'String')); if isnan(val) || val < 0 || val > 180, val = 0; set(hObject, 'String', '0'); end
set(handles.M2_slider, 'Value', val); 
end

function M3_slider_Callback(hObject, eventdata, handles)
val = round(get(hObject, 'Value')); set(handles.M3_input, 'String', num2str(val)); rxButton_Callback(handles.rxButton, [], handles);
end
function M3_input_Callback(hObject, eventdata, handles)
val = str2double(get(hObject, 'String')); if isnan(val) || val < 0 || val > 180, val = 0; set(hObject, 'String', '0'); end
set(handles.M3_slider, 'Value', val); 
end

function M4_slider_Callback(hObject, eventdata, handles)
val = round(get(hObject, 'Value')); set(handles.M4_input, 'String', num2str(val)); rxButton_Callback(handles.rxButton, [], handles);
end
function M4_input_Callback(hObject, eventdata, handles)
val = str2double(get(hObject, 'String')); if isnan(val) || val < 0 || val > 180, val = 0; set(hObject, 'String', '0'); end
set(handles.M4_slider, 'Value', val); 
end

function M5_slider_Callback(hObject, eventdata, handles)
val = round(get(hObject, 'Value')); set(handles.M5_input, 'String', num2str(val)); rxButton_Callback(handles.rxButton, [], handles);
end
function M5_input_Callback(hObject, eventdata, handles)
val = str2double(get(hObject, 'String')); if isnan(val) || val < 0 || val > 180, val = 0; set(hObject, 'String', '0'); end
set(handles.M5_slider, 'Value', val); 
end

% =========================================================================
% KONUM PANELİ SENKRONİZASYONLARI VE TERS KİNEMATİK HESABI
% =========================================================================

% --- X Ekseni ---
function X_slider_Callback(hObject, eventdata, handles)
val = round(get(hObject, 'Value')); set(handles.X_input, 'String', num2str(val)); konum_gonder_btn_Callback(handles.konum_gonder_btn, [], handles);
end

function X_input_Callback(hObject, eventdata, handles)
val = str2double(get(hObject, 'String')); if isnan(val), val = 0; set(hObject, 'String', '0'); end
set(handles.X_slider, 'Value', val); konum_gonder_btn_Callback(handles.konum_gonder_btn, [], handles);
end

% --- Y Ekseni ---
function Y_slider_Callback(hObject, eventdata, handles)
val = round(get(hObject, 'Value')); set(handles.Y_input, 'String', num2str(val)); konum_gonder_btn_Callback(handles.konum_gonder_btn, [], handles);
end

function Y_input_Callback(hObject, eventdata, handles)
val = str2double(get(hObject, 'String')); if isnan(val), val = 0; set(hObject, 'String', '0'); end
set(handles.Y_slider, 'Value', val); konum_gonder_btn_Callback(handles.konum_gonder_btn, [], handles);
end

% --- Z Ekseni (Şimdilik Boş Çalışsın) ---
function Z_slider_Callback(hObject, eventdata, handles)
val = round(get(hObject, 'Value')); 
set(handles.Z_input, 'String', num2str(val)); 
end

function Z_input_Callback(hObject, eventdata, handles)
val = str2double(get(hObject, 'String')); 
if isnan(val), val = 0; set(hObject, 'String', '0'); end
set(handles.Z_slider, 'Value', val); 
end

% --- TERS KİNEMATİK GÖNDER BUTONU ---
function konum_gonder_btn_Callback(hObject, eventdata, handles)
    px = str2double(get(handles.X_input, 'String'));
    py = str2double(get(handles.Y_input, 'String'));
    
    l1 = 15;
    l2 = 11.6;
    
    a_fi = (px^2 + py^2 - l1^2 - l2^2) / (2 * l1 * l2);
    
    if abs(a_fi) > 1
        set(handles.konum_txt, 'String', 'HATA: Hedef menzil dışında!', 'ForegroundColor', [1 0 0]);
        set(handles.alert_btn, 'BackgroundColor', [1 0 0]);
        return; 
    end
    
    fi_1 = atan2(sqrt(1 - a_fi^2), a_fi);   % Bilek Aşağı
    fi_2 = atan2(-sqrt(1 - a_fi^2), a_fi);  % Bilek Yukarı
    
    theta1_prime_1 = atan2(py, px) - atan2(l2 * sin(fi_1), l1 + l2 * cos(fi_1));
    theta1_prime_2 = atan2(py, px) - atan2(l2 * sin(fi_2), l1 + l2 * cos(fi_2));
    
    theta1_1 = round(180 - rad2deg(theta1_prime_1));
    theta1_2 = round(180 - rad2deg(theta1_prime_2));
    
    theta2_1 = round(rad2deg(fi_1) + 90);
    theta2_2 = round(rad2deg(fi_2) + 90);
    
    if get(handles.bilek_yukari_rbtn, 'Value') == 1
        theta1 = theta1_2;
        theta2 = theta2_2;
    else
        theta1 = theta1_1;
        theta2 = theta2_1;
    end
    
    tolerans = 15;
    [theta1, theta1_gecerli] = aci_kontrol(theta1, tolerans);
    [theta2, theta2_gecerli] = aci_kontrol(theta2, tolerans);
    
    if ~theta1_gecerli || ~theta2_gecerli
        set(handles.konum_txt, 'String', 'HATA: Açı sınırların çok dışında!', 'ForegroundColor', [1 0 0]);
        set(handles.alert_btn, 'BackgroundColor', [1 0 0]);
        return;
    end
    
    set(handles.M2_input, 'String', num2str(theta1));
    set(handles.M2_slider, 'Value', theta1);
    
    set(handles.M3_input, 'String', num2str(theta2));
    set(handles.M3_slider, 'Value', theta2);

    hipo_uzunluk = sqrt(px^2 + py^2)
    
    set(handles.konum_txt, 'String', sprintf('Hedef X:%.1f Y:%.1f -> M2=%d°, M3=%d° ; hipo=%.2f', px, py, theta1, theta2,hipo_uzunluk), 'ForegroundColor', [0 0 0]);
    set(handles.alert_btn, 'BackgroundColor', [0 0.6 0]);
    
    rxButton_Callback(handles.rxButton, [], handles);
end



% ================= DC MOTOR GÖNDERİMİ VE KLAVYE/FARE KONTROLÜ =================
function dc_gonder(handles, cmd_char, val)
if ~isfield(handles, 'serConn'), return; end
try
    paket = [uint8(254), uint8(cmd_char), uint8(val)];
    write(handles.serConn, paket, 'uint8');
    
    currList = get(handles.history_box, 'String');
    if isequal(currList, {''}), currList = {}; end
    switch cmd_char
        case 'F', etiket = 'ILERI'; case 'R', etiket = 'GERI';
        case 'L', etiket = 'SOL DÖN'; case 'G', etiket = 'SAG DÖN';
        case 'S', etiket = 'DUR'; case 'V', etiket = ['HIZ: %' num2str(val)];
        otherwise, etiket = cmd_char;
    end
    currList{end+1} = ['[DC] ' datestr(now,'HH:MM:SS') ' -> ' etiket];
    set(handles.history_box, 'String', currList);
    set(handles.history_box, 'Value',  length(currList));
catch
end
end 

function basili_tut_basladi(hObject, handles, yon_harfi)
handles.dc_moving = true;
guidata(hObject, handles);
dc_gonder(handles, yon_harfi, 0);
end 
function AnaPencere_FareBirakildi(hObject, handles)
if isfield(handles, 'dc_moving') && handles.dc_moving == true
    handles.dc_moving = false;
    guidata(hObject, handles);
    dc_gonder(handles, 'S', 0);
end
end 
function AnaPencere_KlavyeBasildi(hObject, eventdata, handles)
if isfield(handles, 'klavye_basili') && handles.klavye_basili == true
    return; 
end
switch lower(eventdata.Key)
    case {'w', 'uparrow'},   handles.klavye_basili = true; handles.dc_moving = true; guidata(hObject, handles); dc_gonder(handles, 'F', 0);
    case {'s', 'downarrow'}, handles.klavye_basili = true; handles.dc_moving = true; guidata(hObject, handles); dc_gonder(handles, 'R', 0);
    case {'a', 'leftarrow'}, handles.klavye_basili = true; handles.dc_moving = true; guidata(hObject, handles); dc_gonder(handles, 'L', 0);
    case {'d', 'rightarrow'},handles.klavye_basili = true; handles.dc_moving = true; guidata(hObject, handles); dc_gonder(handles, 'G', 0);
end
end 
function AnaPencere_KlavyeBirakildi(hObject, eventdata, handles)
if any(strcmp(lower(eventdata.Key), {'w', 'a', 's', 'd', 'uparrow', 'downarrow', 'leftarrow', 'rightarrow'}))
    handles.klavye_basili = false;
    handles.dc_moving = false;
    guidata(hObject, handles);
    dc_gonder(handles, 'S', 0);
end
end 
function btn_dur_Callback(hObject, eventdata, handles)
dc_gonder(handles, 'S', 0);
end 
function hiz_slider_Callback(hObject, eventdata, handles)
val = round(get(hObject, 'Value'));
set(handles.hiz_deger_text, 'String', ['Hız: %' num2str(val)]);
handles.dc_hiz = val;
guidata(hObject, handles);
dc_gonder(handles, 'V', val);
end 

% ================= OTOMASYON FONKSİYONLARI =================
function adim_kaydet_btn_Callback(hObject, eventdata, handles)
m1 = str2double(get(handles.M1_input, 'String')); m2 = str2double(get(handles.M2_input, 'String'));
m3 = str2double(get(handles.M3_input, 'String')); m4 = str2double(get(handles.M4_input, 'String'));
m5 = str2double(get(handles.M5_input, 'String'));
yeni_adim = [m1, m2, m3, m4, m5];
handles.otomasyon_adimlari = [handles.otomasyon_adimlari; yeni_adim];
adim_sayisi = size(handles.otomasyon_adimlari, 1);
if isfield(handles, 'otomasyon_listbox')
    liste_handle = handles.otomasyon_listbox;
elseif isfield(handles, 'listbox3')
    liste_handle = handles.listbox3;
else
    return;
end
liste = get(liste_handle, 'String');
if isempty(liste) || isequal(liste, {''}), liste = {}; end
liste{end+1} = sprintf('Adım %d: [%d°, %d°, %d°, %d°, %d°]', adim_sayisi, m1, m2, m3, m4, m5);
set(liste_handle, 'String', liste);
set(liste_handle, 'Value', length(liste)); 
guidata(hObject, handles);
end 
function sifirla_btn_Callback(hObject, eventdata, handles)
handles.otomasyon_aktif = false; 
handles.otomasyon_adimlari = []; 
handles.gecerli_adim = 1;        
if isfield(handles, 'otomasyon_listbox')
    set(handles.otomasyon_listbox, 'String', {}); set(handles.otomasyon_listbox, 'Value', 1);
elseif isfield(handles, 'listbox3')
    set(handles.listbox3, 'String', {}); set(handles.listbox3, 'Value', 1);
end
guidata(hObject, handles);
end 
function dur_btn_Callback(hObject, eventdata, handles)
handles.otomasyon_aktif = false;
guidata(hObject, handles);
end 
function baslat_btn_Callback(hObject, eventdata, handles)
if isempty(handles.otomasyon_adimlari)
    errordlg('Oynatılacak adım yok! Lütfen önce "Adımı Kaydet" ile pozisyon ekleyin.');
    return;
end
if handles.otomasyon_aktif
    return; 
end
handles.otomasyon_aktif = true;
guidata(hObject, handles);
if isfield(handles, 'otomasyon_listbox')
    liste_handle = handles.otomasyon_listbox;
else
    liste_handle = handles.listbox3;
end
while handles.otomasyon_aktif
    handles = guidata(hObject); 
    if ~handles.otomasyon_aktif, break; end
    
    adim_no = handles.gecerli_adim;
    degerler = handles.otomasyon_adimlari(adim_no, :);
    
    set(handles.M1_input, 'String', num2str(degerler(1))); set(handles.M2_input, 'String', num2str(degerler(2)));
    set(handles.M3_input, 'String', num2str(degerler(3))); set(handles.M4_input, 'String', num2str(degerler(4)));
    set(handles.M5_input, 'String', num2str(degerler(5)));
    
    set(handles.M1_slider, 'Value', degerler(1)); set(handles.M2_slider, 'Value', degerler(2));
    set(handles.M3_slider, 'Value', degerler(3)); set(handles.M4_slider, 'Value', degerler(4));
    set(handles.M5_slider, 'Value', degerler(5));
    
    set(liste_handle, 'Value', adim_no);
    rxButton_Callback(handles.rxButton, [], handles);
    
    handles.gecerli_adim = handles.gecerli_adim + 1;
    if handles.gecerli_adim > size(handles.otomasyon_adimlari, 1)
        handles.gecerli_adim = 1;
    end
    guidata(hObject, handles);
    
    try 
        hiz_val = get(handles.otomasyon_hiz_slider, 'Value');
    catch
        hiz_val = 50; 
    end
    
    bekleme_suresi = (100 - hiz_val) / 33 + 0.2; 
    adim_sayisi = max(1, round(bekleme_suresi * 10)); 
    
    for k = 1:adim_sayisi
        pause(0.1);
        drawnow limitrate; 
        handles = guidata(hObject);
        if ~handles.otomasyon_aktif, break; end
    end
end
end 

% ================= MATLAB .FIG DOSYASI GÜVENLİK BLOKLARI =================
function portList_Callback(hObject, eventdata, handles)
end
function portList_CreateFcn(hObject, eventdata, handles)
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor')), set(hObject,'BackgroundColor','white'); end
end
function history_box_Callback(hObject, eventdata, handles)
end
function history_box_CreateFcn(hObject, eventdata, handles)
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor')), set(hObject,'BackgroundColor','white'); end
end
function Tx_send_CreateFcn(hObject, eventdata, handles)
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor')), set(hObject,'BackgroundColor','white'); end
end
function baudRateText_Callback(hObject, eventdata, handles)
end
function baudRateText_CreateFcn(hObject, eventdata, handles)
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor')), set(hObject,'BackgroundColor','white'); end
end
function M1_input_CreateFcn(hObject, eventdata, handles)
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor')), set(hObject,'BackgroundColor','white'); end
end
function M2_input_CreateFcn(hObject, eventdata, handles)
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor')), set(hObject,'BackgroundColor','white'); end
end
function M3_input_CreateFcn(hObject, eventdata, handles)
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor')), set(hObject,'BackgroundColor','white'); end
end
function M4_input_CreateFcn(hObject, eventdata, handles)
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor')), set(hObject,'BackgroundColor','white'); end
end
function M5_input_CreateFcn(hObject, eventdata, handles)
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor')), set(hObject,'BackgroundColor','white'); end
end
function M1_slider_CreateFcn(hObject, eventdata, handles)
if isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor')), set(hObject,'BackgroundColor',[.9 .9 .9]); end
end
function M2_slider_CreateFcn(hObject, eventdata, handles)
if isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor')), set(hObject,'BackgroundColor',[.9 .9 .9]); end
end
function M3_slider_CreateFcn(hObject, eventdata, handles)
if isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor')), set(hObject,'BackgroundColor',[.9 .9 .9]); end
end
function M4_slider_CreateFcn(hObject, eventdata, handles)
if isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor')), set(hObject,'BackgroundColor',[.9 .9 .9]); end
end
function M5_slider_CreateFcn(hObject, eventdata, handles)
if isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor')), set(hObject,'BackgroundColor',[.9 .9 .9]); end
end
function hiz_deger_text_Callback(hObject, eventdata, handles)
end
function hiz_deger_text_CreateFcn(hObject, eventdata, handles)
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor')), set(hObject,'BackgroundColor','white'); end
end
function otomasyon_listbox_Callback(hObject, eventdata, handles)
end
function otomasyon_listbox_CreateFcn(hObject, eventdata, handles)
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor')), set(hObject,'BackgroundColor','white'); end
end
function listbox3_Callback(hObject, eventdata, handles)
end
function listbox3_CreateFcn(hObject, eventdata, handles)
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor')), set(hObject,'BackgroundColor','white'); end
end
function otomasyon_hiz_slider_Callback(hObject, eventdata, handles)
end
function otomasyon_hiz_slider_CreateFcn(hObject, eventdata, handles)
if isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor')), set(hObject,'BackgroundColor',[.9 .9 .9]); end
end
function edit12_Callback(hObject, eventdata, handles)
end
function edit12_CreateFcn(hObject, eventdata, handles)
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor')), set(hObject,'BackgroundColor','white'); end
end
function hiz_slider_CreateFcn(hObject, eventdata, handles)
if isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor')), set(hObject,'BackgroundColor',[.9 .9 .9]); end
end

% --- KONUM PANELİ GÜVENLİK FONKSİYONLARI ---
function X_slider_CreateFcn(hObject, eventdata, handles)
if isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor')), set(hObject,'BackgroundColor',[.9 .9 .9]); end
end
function X_input_CreateFcn(hObject, eventdata, handles)
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor')), set(hObject,'BackgroundColor','white'); end
end
function Y_slider_CreateFcn(hObject, eventdata, handles)
if isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor')), set(hObject,'BackgroundColor',[.9 .9 .9]); end
end
function Y_input_CreateFcn(hObject, eventdata, handles)
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor')), set(hObject,'BackgroundColor','white'); end
end
function Z_slider_CreateFcn(hObject, eventdata, handles)
if isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor')), set(hObject,'BackgroundColor',[.9 .9 .9]); end
end
function Z_input_CreateFcn(hObject, eventdata, handles)
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor')), set(hObject,'BackgroundColor','white'); end
end
