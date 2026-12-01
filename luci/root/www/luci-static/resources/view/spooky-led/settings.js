'use strict';
'require view';
'require rpc';
var call = function(method, params) {
    return rpc.declare({object: 'spooky-led', method: method, params: params || [], expect: {'': {}}, reject: true});
};
var get = call('get'), save = call('save', ['settings']), service = call('service', ['action']), preview = call('preview', ['color', 'effect']);
var colors = ['blue','orange','white','off'];
var effects = 'steady heartbeat breath wave slow fast double triple pulse alternate custom morse timer netdev wifi-rx wifi-tx wifi-assoc wifi-radio wifi-tpt activity off'.split(' ');
var profiles = ['NORMAL','TESTING','ERROR','UNKNOWN','STRATEGY','SSH','INTERNET','CPU','THERMAL','SECURITY','DEVICE','UPDATE'];
var keys = ["BLUE_LED","ORANGE_LED","NORMAL_COLOR","NORMAL_EFFECT","TESTING_COLOR","TESTING_EFFECT","ERROR_COLOR","ERROR_EFFECT","UNKNOWN_COLOR","UNKNOWN_EFFECT","UNKNOWN_AFTER","POLL_SECONDS","UBUS_TIMEOUT","PRIORITY","REQUIRE_VPN","MONITOR_MODE","FAST_ON_MS","FAST_OFF_MS","SLOW_ON_MS","SLOW_OFF_MS","TIMER_ON_MS","TIMER_OFF_MS","BREATH_MS","NETDEV","WIFI_PHY","WAVE_STEPS","CUSTOM_STEPS","NIGHT_START","NIGHT_END","STRATEGY_COLOR","STRATEGY_EFFECT","SSH_COLOR","SSH_EFFECT","INTERNET_COLOR","INTERNET_EFFECT","CPU_COLOR","CPU_EFFECT","THERMAL_COLOR","THERMAL_EFFECT","SECURITY_COLOR","SECURITY_EFFECT","DEVICE_COLOR","DEVICE_EFFECT","UPDATE_COLOR","UPDATE_EFFECT","STRATEGY_ALERT_SECONDS","DETECT_CPU","CPU_THRESHOLD","DETECT_THERMAL","THERMAL_THRESHOLD","DETECT_DEVICE","DEVICE_ALERT_SECONDS","DETECT_INTERNET","INTERNET_TARGET","INTERNET_INTERVAL","INTERNET_FAILURES"];
var strings = {
    en: ['Service','Running','Stopped','Autostart enabled','Autostart disabled','Settings','LED channels and triggers','Profiles','Advanced','Save configuration','Restart','Start','Stop','Enable autostart','Disable autostart','Refresh status','Hardware preview','Stop automatic mode first. Preview uses saved LED names and timings.','Saving replaces the literal configuration and creates /etc/spooky-led.conf.bak. Restart to apply.','Online configurator','Choose two distinct physical LEDs. Do not select Wi-Fi radio LEDs.','Color','Effect','Preview','Request failed'],
    ru: ['Служба','Запущена','Остановлена','Автозапуск включён','Автозапуск отключён','Настройки','Светодиоды и триггеры','Профили','Дополнительно','Сохранить настройки','Перезапустить','Запустить','Остановить','Включить автозапуск','Отключить автозапуск','Обновить статус','Проверка на роутере','Сначала останови автоматический режим. Используются сохранённые LED и тайминги.','Сохранение заменяет конфиг и создаёт /etc/spooky-led.conf.bak. Для применения перезапусти службу.','Онлайн-конфигуратор','Выбери два разных физических LED. Не выбирай индикаторы радиомодулей Wi-Fi.','Цвет','Эффект','Проверить','Ошибка запроса'],
    zh: ['服务','运行中','已停止','开机启动已启用','开机启动已禁用','设置','LED 与触发器','配置组','高级','保存配置','重启','启动','停止','启用开机启动','禁用开机启动','刷新状态','硬件预览','请先停止自动模式。预览使用已保存的 LED 和时间设置。','保存会替换配置并备份到 /etc/spooky-led.conf.bak，重启后生效。','在线配置工具','请选择两个不同的物理 LED，勿选择 Wi-Fi 无线电 LED。','颜色','效果','预览','请求失败']
};
var profileLabels = {en:['Normal','Zapret testing','VPN / Steer error','Unknown','Strategy','SSH','Internet','CPU','Temperature','Security','Device','Update'],ru:['Норма','Тест Zapret','Ошибка VPN / Steer','Неизвестно','Стратегия','SSH','Интернет','CPU','Температура','Безопасность','Устройство','Обновление'],zh:['正常','Zapret 测试','VPN / Steer 错误','未知','策略','SSH','互联网','CPU','温度','安全','设备','更新']};
function text(tag, value, attrs) { var el=E(tag, attrs || {}); el.textContent=String(value); return el; }
function select(values, current) {
    var el=E('select', {'class':'cbi-input-select'});
    values.forEach(function(v) { el.appendChild(text('option',v,{value:v})); });
    el.value=current; return el;
}
function checked(reply) {
    if (!reply || (reply.ok !== true && reply.ok !== 1)) throw new Error(reply && reply.message || 'Invalid RPC response');
    return reply;
}
// PRESETS CORE START
var presetNames=['Heartbeat','Ghost','Stealth','Cyberpunk','Minimal','Network Monitor'];
var presetProfiles=['NORMAL','TESTING','ERROR','UNKNOWN','STRATEGY','SSH','INTERNET','CPU','THERMAL','SECURITY','DEVICE','UPDATE'];
var presetColors=['blue','orange','white','off'];
var presetEffects='steady heartbeat breath wave slow fast double triple pulse alternate custom morse timer netdev wifi-rx wifi-tx wifi-assoc wifi-radio wifi-tpt activity off'.split(' ');
var presetTiming={FAST_ON_MS:[1,60000],FAST_OFF_MS:[1,60000],SLOW_ON_MS:[1,60000],SLOW_OFF_MS:[1,60000],TIMER_ON_MS:[1,60000],TIMER_OFF_MS:[1,60000],BREATH_MS:[50,60000]};
var builtinPresets={
    Heartbeat:{NORMAL_COLOR:'blue',NORMAL_EFFECT:'heartbeat',TESTING_COLOR:'white',TESTING_EFFECT:'breath',ERROR_COLOR:'orange',ERROR_EFFECT:'fast',UNKNOWN_COLOR:'off',UNKNOWN_EFFECT:'off'},
    Ghost:{NORMAL_COLOR:'white',NORMAL_EFFECT:'breath',TESTING_COLOR:'white',TESTING_EFFECT:'wave',ERROR_COLOR:'orange',ERROR_EFFECT:'double',UNKNOWN_COLOR:'off',UNKNOWN_EFFECT:'off'},
    Stealth:{NORMAL_COLOR:'off',NORMAL_EFFECT:'off',TESTING_COLOR:'off',TESTING_EFFECT:'off',ERROR_COLOR:'orange',ERROR_EFFECT:'pulse',UNKNOWN_COLOR:'off',UNKNOWN_EFFECT:'off'},
    Cyberpunk:{NORMAL_COLOR:'blue',NORMAL_EFFECT:'custom',CUSTOM_STEPS:'1 100 0 100 1 300 0 150 1 100 0 650',TESTING_COLOR:'white',TESTING_EFFECT:'wave',ERROR_COLOR:'orange',ERROR_EFFECT:'triple',UNKNOWN_COLOR:'off',UNKNOWN_EFFECT:'off'},
    Minimal:{NORMAL_COLOR:'blue',NORMAL_EFFECT:'steady',TESTING_COLOR:'white',TESTING_EFFECT:'slow',ERROR_COLOR:'orange',ERROR_EFFECT:'steady',UNKNOWN_COLOR:'off',UNKNOWN_EFFECT:'off'},
    'Network Monitor':{NORMAL_COLOR:'blue',NORMAL_EFFECT:'netdev',TESTING_COLOR:'white',TESTING_EFFECT:'heartbeat',ERROR_COLOR:'orange',ERROR_EFFECT:'fast',UNKNOWN_COLOR:'off',UNKNOWN_EFFECT:'off'}
};
function presetValid(k,v){
    if(typeof v!=='string')return false;
    if(presetProfiles.some(function(p){return k===p+'_COLOR';}))return presetColors.indexOf(v)>=0;
    if(presetProfiles.some(function(p){return k===p+'_EFFECT';}))return presetEffects.indexOf(v)>=0;
    if(Object.prototype.hasOwnProperty.call(presetTiming,k)){var n=presetTiming[k];return /^(0|[1-9]\d*)$/.test(v)&&Number(v)>=n[0]&&Number(v)<=n[1];}
    if(k==='WAVE_STEPS'||k==='CUSTOM_STEPS'){
        if(!/^[01]\s+[1-9]\d*(?:\s+[01]\s+[1-9]\d*)+$/.test(v)||v.length>1024)return false;
        var a=v.split(/\s+/);return a.length<=128&&a.every(function(x,i){return i%2===0||Number(x)<=60000;})&&!/[^0-9 ]/.test(v);
    }
    return false;
}
function presetMake(values){
    var settings={};Object.keys(values).forEach(function(k){if(presetValid(k,values[k]))settings[k]=values[k];});
    return JSON.stringify({format:'spooky-led-preset',version:1,settings:settings},null,2);
}
function presetParse(raw){
    if(typeof raw!=='string'||raw.length>16384)throw Error('Preset too large');
    var p=JSON.parse(raw);
    if(!p||Array.isArray(p)||p.format!=='spooky-led-preset'||p.version!==1||!p.settings||typeof p.settings!=='object'||Array.isArray(p.settings))throw Error('Invalid preset format');
    var result={},keys=Object.keys(p.settings);
    if(!keys.length||keys.length>40)throw Error('Invalid preset size');
    keys.forEach(function(k){if(!presetValid(k,p.settings[k]))throw Error('Invalid preset field: '+k);result[k]=p.settings[k];});
    return result;
}
function presetMerge(current,patch){
    var next=Object.assign({},current);
    Object.keys(patch).forEach(function(k){if(!presetValid(k,patch[k]))throw Error('Invalid preset field: '+k);next[k]=patch[k];});
    return next;
}
var presetLore = {"en":[["Heartbeat","The everyday choice. Blue heartbeat, white testing, fast orange warning.","Something in the machine is alive."],["Ghost","For a calmer setup. White breathing, white testing wave, double orange error flash.","The ghost is in the shell."],["Stealth","For bedrooms and dark setups. Normal and testing stay dark; a short orange pulse signals an error.","Seen by nobody. Listening to nothing but its own status."],["Cyberpunk","For a custom desk or field rig. Irregular blue pulses, white testing wave, triple orange error flash.","Night City called. Your router declined the connection."],["Minimal","For people who want readable status without constant flashing. Solid blue, slow white testing, solid orange error.","Less light, more signal."],["Network Monitor","For watching interface link/activity. Blue netdev, white testing heartbeat, fast orange error. Requires the netdev trigger.","A heartbeat measured in packets."]],"ru":[["Heartbeat","На каждый день. Синее сердцебиение, белое дыхание при тесте, быстрое оранжевое мигание при ошибке.","Кажется, внутри что-то живое."],["Ghost","Для спокойного сетапа. Белое дыхание, белая волна при тесте и двойная оранжевая вспышка при ошибке.","Призрак поселился в оболочке."],["Stealth","Для спальни и тёмного рабочего места. В норме и при тесте свет выключен, ошибка — короткие оранжевые импульсы.","Никто не видит. Но он на посту."],["Cyberpunk","Для кастомной сборки и ночного сетапа. Неровные синие импульсы, белая волна при тесте, тройная оранжевая вспышка при ошибке.","Найт-Сити звонил. Роутер отклонил соединение."],["Minimal","Для тех, кому нужен понятный статус без постоянного мигания. Синий свет, медленный белый при тесте, постоянный оранжевый при ошибке.","Меньше света, больше смысла."],["Network Monitor","Для наблюдения за линком и активностью интерфейса. Синий netdev, белое сердцебиение при тесте, быстрая оранжевая ошибка. Нужен триггер netdev.","Пульс, измеряемый пакетами."]],"zh":[["Heartbeat","日常使用。蓝色心跳、测试时白色呼吸、故障时橙色快闪。","机器内部似乎有什么活着。"],["Ghost","安静的桌面。白色呼吸、测试时白色波动、故障时橙色双闪。","幽灵住进了外壳。"],["Stealth","适合卧室和暗光环境。正常与测试时熄灭，故障时橙色短脉冲。","无人看见，却始终值守。"],["Cyberpunk","适合个性化设备。蓝色不规则脉冲、测试时白色波动、故障时橙色三闪。","夜之城来电，路由器拒绝连接。"],["Minimal","适合不喜欢持续闪烁的人。蓝色常亮、测试时白色慢闪、故障时橙色常亮。","更少灯光，更多信息。"],["Network Monitor","观察网络接口链路和活动。蓝色 netdev、测试时白色心跳、故障时橙色快闪。需支持 netdev 触发器。","用数据包测量心跳。"]]};
// PRESETS CORE END

var presetText={"en":["Presets","Only LED colors, effects and timings are transferred. Other settings stay unchanged.","Apply preset","Export appearance JSON","Import JSON","Preset applied to form. Review before saving.","Invalid preset: ","Paste preset JSON here","Download preset"],"ru":["Пресеты","Переносятся только цвета, эффекты и тайминги. Остальные настройки сохраняются.","Применить пресет","Экспорт оформления JSON","Импорт JSON","Пресет подставлен в форму. Проверь перед сохранением.","Ошибка пресета: ","Вставь JSON пресета сюда","Скачать пресет"],"zh":["预设","仅传输 LED 颜色、效果和时间。其他设置保持不变。","应用预设","导出外观 JSON","导入 JSON","已填入表单，请检查后保存。","预设错误：","在此粘贴预设 JSON","下载预设"]};
return view.extend({
    load: function() { return get().then(checked); },
    render: function(data) {
        var lang=(document.documentElement.lang || navigator.language || 'en').slice(0,2);
        if (!strings[lang]) lang='en';
        var t=strings[lang], fields={}, buttons=[], busy=false;
        var status=text('p','',{'role':'status','aria-live':'polite'});
        var serviceState=text('p','');
        var root=E('div'), settings=data.settings || {}, leds=data.leds || [];
        function setStatus(d) { serviceState.textContent=(d.running?t[1]:t[2])+' · '+(d.enabled?t[3]:t[4]); }
        setStatus(data);
        function button(label, fn) {
            var b=text('button',label,{'type':'button','class':'btn cbi-button'});
            b.addEventListener('click',function(){
                if(busy)return; busy=true; buttons.forEach(function(x){x.disabled=true;});
                Promise.resolve().then(fn).then(function(r){status.textContent=r || '';}).catch(function(e){status.textContent=t[24]+': '+e.message;}).finally(function(){busy=false;buttons.forEach(function(x){x.disabled=false;});});
            });
            buttons.push(b); return b;
        }
        function row(label, el) { return E('div',{'class':'cbi-value'},[text('label',label,{'class':'cbi-value-title'}),E('div',{'class':'cbi-value-field'},[el])]); }
        function field(k, choices) {
            var value=String(settings[k] == null ? '' : settings[k]), el;
            if(choices) { choices=choices.slice();if(choices.indexOf(value)<0)choices.unshift(value);el=select(choices,value); }
            else { el=E('input',{'class':'cbi-input-text','type':k.indexOf('NIGHT_')===0?'time':'text'});el.value=value; }
            el.setAttribute('aria-label',k);fields[k]=el;return row(k,el);
        }
        function section(title, content){return E('div',{'class':'cbi-section'},[text('h3',title)].concat(content));}
        function refresh(){return get().then(checked).then(function(d){setStatus(d);return d;});}
        var actions=['start','stop','restart','enable','disable'], actionNames=[t[11],t[12],t[10],t[13],t[14]];
        root.appendChild(text('h2','Spooky LED'));
        root.appendChild(E('p',{},[text('a',t[19],{href:'https://farmilarington.github.io/Spooky-LED/',target:'_blank',rel:'noopener noreferrer'})]));
        root.appendChild(section(t[0],[serviceState,E('div',{},actions.map(function(a,i){return button(actionNames[i],function(){return service(a).then(checked).then(function(r){return refresh().then(function(){return r.message;});});});}).concat([button(t[15],function(){return refresh().then(function(){return '';});})]))]));
        var names=leds.map(function(d){return d.name;});
        var help={en:['Hardware diagnostics (saved config)','Use detected LED pair','No unique pair detected. Select manually.','Suggested pair applied to form only; save and restart to apply.','Selected profile compatibility (unsaved form)','Missing trigger: '],ru:['Диагностика оборудования (сохранённый конфиг)','Подставить найденную пару LED','Однозначная пара не найдена. Выбери вручную.','Пара подставлена в форму. Для применения сохрани и перезапусти.','Совместимость профилей (текущая форма)','Нет триггера: '],zh:['硬件诊断（已保存配置）','使用检测到的 LED 对','未找到唯一匹配，请手动选择。','已填入表单，保存并重启后生效。','配置兼容性（当前表单）','缺少触发器：']}[lang];
        var diag=text('pre',data.diagnostics || '—'), match=String(data.suggestion || '').match(/^BLUE_LED=([^\n]+)\nORANGE_LED=([^\n]+)$/);
        var compat=text('pre','');
        function requirements(){
            var out=[], b=fields.BLUE_LED.value, y=fields.ORANGE_LED.value;
            function has(name,need){var d=leds.find(function(x){return x.name===name;});return !!d && String(d.triggers).replace(/[\[\]]/g,' ').split(/\s+/).indexOf(need)>=0;}
            profiles.forEach(function(p){
                var c=fields[p+'_COLOR'].value,e=fields[p+'_EFFECT'].value,both=c==='white'||e==='alternate';
                var need=e==='heartbeat'?(both?'pattern':'heartbeat'):['breath','wave','double','triple','pulse','alternate','custom','morse'].indexOf(e)>=0?'pattern':['fast','slow','timer'].indexOf(e)>=0?'timer':e.indexOf('wifi-')===0?fields.WIFI_PHY.value+e.slice(5):['netdev','activity'].indexOf(e)>=0?e:'none';
                var chosen=c==='off'||e==='off'?[]:both?[b,y]:[c==='blue'?b:y];
                var missing=b===y||!has(b,'none')||!has(y,'none')?'LED pair / none':chosen.filter(function(n){return !has(n,need);}).map(function(n){return n+' / '+need;}).join(', ');
                out.push((missing?'WARN ':'OK   ')+p+(missing?' · '+help[5]+missing:''));
            });compat.textContent=out.join('\n');
        }
        root.appendChild(section(t[5],[text('p',t[20]),field('BLUE_LED',names),field('ORANGE_LED',names),field('MONITOR_MODE',['zms','standalone']),field('PRIORITY',['error','testing']),field('REQUIRE_VPN',['1','0']),field('NIGHT_START'),field('NIGHT_END')]));
        var cards=profiles.map(function(p,i){return section(profileLabels[lang][i],[field(p+'_COLOR',colors),field(p+'_EFFECT',effects)]);});
        root.appendChild(section(t[7],cards));
        var detectorKeys=["DETECT_CPU","CPU_THRESHOLD","DETECT_THERMAL","THERMAL_THRESHOLD","DETECT_DEVICE","DEVICE_ALERT_SECONDS","DETECT_INTERNET","INTERNET_TARGET","INTERNET_INTERVAL","INTERNET_FAILURES"];
        var detectorText={en:['Automatic detectors','Disabled by default. ICMP checks only the configured endpoint; temperature is the highest readable thermal zone. DHCP leases are not a live device inventory.'],ru:['Автоматические детекторы','По умолчанию выключены. ICMP проверяет только заданный адрес; температура — максимум доступных термозон. DHCP не является списком активных устройств.'],zh:['自动检测器','默认关闭。ICMP 仅检测指定地址；温度为可读热区最高值；DHCP 租约不代表实时设备列表。']}[lang];
        root.appendChild(section(detectorText[0],[text('p',detectorText[1])].concat(detectorKeys.map(function(k){return field(k,k.indexOf('DETECT_')===0?['0','1']:null);}))));
        root.appendChild(section(t[8],keys.filter(function(k){return !fields[k];}).map(function(k){return field(k);})));
        var info=E('details',{},[text('summary',t[6])].concat(leds.map(function(d){return text('p',d.name+' · max='+d.max+' · '+d.triggers);})));
        root.appendChild(info);
        var suggest=match?button(help[1],function(){fields.BLUE_LED.value=match[1];fields.ORANGE_LED.value=match[2];requirements();return help[3];}):text('p',help[2]);
        root.appendChild(section(help[0],[diag,suggest,button(t[15],function(){return get().then(checked).then(function(d){diag.textContent=d.diagnostics || '—';setStatus(d);return '';});})]));
        root.appendChild(section(help[4],[compat]));
        var pt=presetText[lang], ps=select(presetNames,'Heartbeat'), pj=E('textarea',{'class':'cbi-input-text','rows':6,'style':'width:100%','placeholder':pt[7],'aria-label':'Preset JSON'});
        function formValues(){var out={};keys.forEach(function(k){out[k]=fields[k].value;});return out;}
        var loreBox=text('p',''), flavorBox=text('p','',{'style':'font-style:italic;opacity:.8'});
        function updateLore(){var item=presetLore[lang].find(function(x){return x[0]===ps.value;});if(item){loreBox.textContent=item[1];flavorBox.textContent='“'+item[2]+'”';}}
        ps.addEventListener('change',updateLore);updateLore();
        function setPreset(patch){var next=presetMerge(formValues(),patch);Object.keys(patch).forEach(function(k){fields[k].value=next[k];});requirements();return pt[5];}
        root.appendChild(section(pt[0],[text('p',pt[1]),ps,loreBox,flavorBox,button(pt[2],function(){return setPreset(builtinPresets[ps.value]);}),button(pt[3],function(){pj.value=presetMake(formValues());return '';}),button(pt[4],function(){return setPreset(presetParse(pj.value));}),pj]));
        Object.keys(fields).forEach(function(k){fields[k].addEventListener('change',requirements);});requirements();
        var pc=select(colors,'blue'), pe=select(effects,'heartbeat');
        root.appendChild(section(t[16],[text('p',t[17]),row(t[21],pc),row(t[22],pe),button(t[23],function(){return preview(pc.value,pe.value).then(checked).then(function(r){return r.message;});})]));
        root.appendChild(section(t[9],[text('p',t[18]),button(t[9],function(){var values={};keys.forEach(function(k){values[k]=fields[k].value;});return save(JSON.stringify(values)).then(checked).then(function(r){return r.message;});}),status]));
        return root;
    },
    handleSave: null,
    handleSaveApply: null,
    handleReset: null
});
