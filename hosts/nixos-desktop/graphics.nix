# Still to be chosen: this machine has an NVIDIA RTX 4060 and an AMD iGPU.
# Enable the driver that matches this machine's GPU (more than one on hybrid laptops).
{
  myConfig.graphics = {
    amd.enable = false;
    intel.enable = false;
    nvidia.enable = false;
  };
}
