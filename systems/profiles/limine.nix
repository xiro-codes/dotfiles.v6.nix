{lib, ...}:
{
	local.bootloader = {
		mode = "uefi";
		uefiType = "limine";
		device = "/dev/nvme0n1";
		addRecoveryOption = false;
	};
}
