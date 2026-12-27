///|
#cfg(target="js")
extern "js" fn install(cb : (String, Int32) -> String) -> Unit =
  #| (cb) => { globalThis.auditGTFS = (text, offset = 0) => {
  #|   if (typeof text !== 'string' || !Number.isInteger(offset) || offset < 0 || offset > 86400)
  #|     return JSON.stringify({error:'Expected CSV text and a stop offset in 0..86400 seconds'});
  #|   return cb(text, offset);
  #| }; }

///|
#cfg(target="js")
fn main {
  install(@headway.audit)
}

///|
#cfg(not(target="js"))
fn main {
  ignore(@headway.audit)
}
