import Gio from 'gi://Gio';
import GLib from 'gi://GLib';
import Shell from 'gi://Shell';
import Clutter from 'gi://Clutter';
import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';

const IFACE = `<node><interface name="dev.burrow.Shot">
<method name="Take"><arg type="s" direction="in" name="path"/></method>
<method name="Move"><arg type="i" direction="in" name="x"/><arg type="i" direction="in" name="y"/></method>
<method name="Click"><arg type="i" direction="in" name="x"/><arg type="i" direction="in" name="y"/></method>
<method name="Key"><arg type="u" direction="in" name="keysym"/><arg type="u" direction="in" name="mods"/></method>
<method name="Type"><arg type="s" direction="in" name="text"/></method>
</interface></node>`;

export default class ShotExt extends Extension {
    enable() {
        const seat = global.stage.context.get_backend().get_default_seat();
        this._ptr = seat.create_virtual_device(Clutter.InputDeviceType.POINTER_DEVICE);
        this._kbd = seat.create_virtual_device(Clutter.InputDeviceType.KEYBOARD_DEVICE);
        this._dbus = Gio.DBusExportedObject.wrapJSObject(IFACE, this);
        this._dbus.export(Gio.DBus.session, '/dev/burrow/Shot');
        this._own = Gio.bus_own_name_on_connection(Gio.DBus.session, 'dev.burrow.Shot', Gio.BusNameOwnerFlags.NONE, null, null);
    }
    disable() { this._dbus?.unexport(); Gio.bus_unown_name(this._own); }
    _t() { return GLib.get_monotonic_time(); }
    async Take(path) {
        const f = Gio.File.new_for_path(path);
        const stream = f.replace(null, false, Gio.FileCreateFlags.NONE, null);
        const s = new Shell.Screenshot();
        await new Promise((res, rej) => s.screenshot(false, stream, (o, r) => { try { o.screenshot_finish(r); res(); } catch (e) { rej(e); } }));
        stream.close(null);
    }
    Move(x, y) { this._ptr.notify_absolute_motion(this._t(), x, y); }
    Click(x, y) {
        this.Move(x, y);
        this._ptr.notify_button(this._t(), Clutter.BUTTON_PRIMARY, Clutter.ButtonState.PRESSED);
        this._ptr.notify_button(this._t(), Clutter.BUTTON_PRIMARY, Clutter.ButtonState.RELEASED);
    }
    Key(keysym, mods) {
        const modKeys = [[1, 0xffe1], [4, 0xffe3], [8, 0xffe9], [64, 0xffeb]].filter(([m]) => mods & m);
        for (const [, k] of modKeys) this._kbd.notify_keyval(this._t(), k, Clutter.KeyState.PRESSED);
        this._kbd.notify_keyval(this._t(), keysym, Clutter.KeyState.PRESSED);
        this._kbd.notify_keyval(this._t(), keysym, Clutter.KeyState.RELEASED);
        for (const [, k] of modKeys.reverse()) this._kbd.notify_keyval(this._t(), k, Clutter.KeyState.RELEASED);
    }
    Type(text) { for (const ch of text) { const k = ch === '\n' ? 0xff0d : ch.codePointAt(0); this.Key(k, 0); } }
}
