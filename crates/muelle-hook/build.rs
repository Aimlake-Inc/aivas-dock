fn main() {
    println!("cargo:rerun-if-changed=build.rs");
    let mut resources = winresource::WindowsResource::new();
    // The DLL is loaded into other programs: complete publisher details, as
    // on AIVAS-Dock.exe, are what antivirus heuristics expect (issue #82), and
    // code signing checks that every signed file names the same product.
    resources.set("ProductName", "AIVAS Dock");
    resources.set("FileDescription", "AIVAS Dock genie minimize hook");
    resources.set("CompanyName", "Aimlake Inc.");
    resources.set("LegalCopyright", "Copyright (c) 2026 Muelle contributors");
    resources.set("OriginalFilename", "aivas_dock_hook.dll");
    resources.set("InternalName", "aivas_dock_hook");
    if let Err(error) = resources.compile() {
        println!("cargo:warning=no se pudieron incrustar los recursos: {error}");
    }
}
