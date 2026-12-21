use eszip::Module;

pub static KHULNASOFT_ESZIP_VERSION: &[u8] = b"1.1";

pub static KHULNASOFT_ESZIP_VERSION_KEY: &str = "---KHULNASOFT-ESZIP-VERSION-ESZIP---";
pub static VFS_ESZIP_KEY: &str = "---KHULNASOFT-VFS-DATA-ESZIP---";
pub static SOURCE_CODE_ESZIP_KEY: &str = "---KHULNASOFT-SOURCE-CODE-ESZIP---";
pub static STATIC_FILES_ESZIP_KEY: &str = "---KHULNASOFT-STATIC-FILES-ESZIP---";

pub trait AsyncEszipDataRead: std::fmt::Debug + Send + Sync {
    fn ensure_module(&self, specifier: &str) -> Option<Module>;
    fn ensure_import_map(&self, specifier: &str) -> Option<Module>;
}
