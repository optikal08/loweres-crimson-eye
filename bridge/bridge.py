import dbus, dbus.service, dbus.mainloop.glib
from gi.repository import GLib
import subprocess, pathlib
IF='org.loweres.CrimsonCursor'
PROPS='org.freedesktop.DBus.Properties'
dbus.mainloop.glib.DBusGMainLoop(set_as_default=True)
bus=dbus.SessionBus()
name=dbus.service.BusName(IF,bus=bus,do_not_queue=True)
class Cursor(dbus.service.Object):
    pos='1280,720'
    @dbus.service.method(IF,in_signature='s',out_signature='')
    def SetPosition(self,pos):
        if pos != self.pos:
            self.pos=str(pos)
            self.PropertiesChanged(IF,{'Position':dbus.String(self.pos,variant_level=1)},[])
    @dbus.service.method(PROPS,in_signature='ss',out_signature='v')
    def Get(self,iface,key):
        if iface==IF and key=='Position': return dbus.String(self.pos,variant_level=1)
        raise dbus.exceptions.DBusException('Unknown property')
    @dbus.service.method(PROPS,in_signature='s',out_signature='a{sv}')
    def GetAll(self,iface):
        return {'Position':dbus.String(self.pos,variant_level=1)} if iface==IF else {}
    @dbus.service.signal(PROPS,signature='sa{sv}as')
    def PropertiesChanged(self,iface,changed,invalidated): pass
obj=Cursor(name,'/Cursor')
def load():
    base=['qdbus6','org.kde.KWin','/Scripting','org.kde.kwin.Scripting.']
    try:
        subprocess.run(base[:-1]+[base[-1]+'unloadScript','crimson-cursor'],capture_output=True,timeout=5)
        r=subprocess.check_output(base[:-1]+[base[-1]+'loadScript',str(pathlib.Path(__file__).with_name('cursor.js')),'crimson-cursor'],text=True,timeout=5)
        if int(r.strip())<0: raise RuntimeError('loadScript failed')
        subprocess.run(base[:-1]+[base[-1]+'start'],check=True,timeout=5)
        return False
    except Exception as e:
        print('KWin setup:',e,flush=True)
        return True
GLib.timeout_add(1000,load)
GLib.MainLoop().run()
