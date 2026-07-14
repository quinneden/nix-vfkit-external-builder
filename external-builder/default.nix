{
  callPackage,
  kernel ? pkgsLinux.linuxKernel.kernels.linux_default,
  lib,
  pkgsLinux,
  vfkit,
  writeShellScript,
}:

let
  initrd = callPackage ./initrd.nix { inherit kernel; };

  vfkitExternalBuilder =
    let
      kernelCmdline = "console=hvc0 init=/init loglevel=4 panic=1";
    in
    writeShellScript "vfkit-external-builder" ''
      while [[ $# -gt 0 ]]; do
        arg="$1"
        shift
        case "$arg" in
          --cpus)
            cpus="$1"
            shift
            ;;
          --memory)
            memory="$1"
            shift
            ;;
          *)
            builderJson="$arg"
            ;;
        esac
      done

      : "''${cpus:=8}"
      : "''${memory:=8192}"

      buildRoot="$PWD"
      cp "$builderJson" "$buildRoot/builder.json"

      ${lib.getExe vfkit} \
        --bootloader linux,kernel=${kernel}/Image,initrd=${initrd}/initrd,cmdline="\"${kernelCmdline}\"" \
        --cpus "$cpus" \
        --device rosetta,mountTag=rosetta \
        --device virtio-fs,sharedDir="$buildRoot",mountTag=buildroot \
        --device virtio-fs,sharedDir=${builtins.storeDir},mountTag=nix-store \
        --device virtio-net,nat \
        --device virtio-serial,logFilePath=/dev/fd/2 \
        --log-level info \
        --memory "$memory"
    '';
in

vfkitExternalBuilder.overrideAttrs (oldAttrs: {
  passthru = (oldAttrs.passthru or { }) // {
    inherit initrd kernel;
  };
})
