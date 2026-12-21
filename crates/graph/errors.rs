use thiserror::Error;

#[derive(Error, Debug)]
pub enum EszipError {
    #[error("unsupported khulnasoft eszip version (expected {expected:?}, found {found:?})")]
    UnsupportedVersion {
        expected: &'static [u8],
        found: Option<Vec<u8>>,
    },
}
