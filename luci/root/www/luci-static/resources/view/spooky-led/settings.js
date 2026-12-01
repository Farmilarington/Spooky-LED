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
