GPU 虚拟化
===

* OpenStack 企业私有云的若干需求（1）：Nova 虚机支持 GPU
http://www.cnblogs.com/sammyliu/p/5179414.html

## Intel KVMGT

* Intel GPU 虚拟化方案 KVMGT 正式进入Linux 内核 4.10
http://blog.sciencenet.cn/blog-279072-1035996.html
* A Full GPU Virtualization Solution with Mediated Pass-Through
https://www.usenix.org/conference/atc14/technical-sessions/presentation/tian
* KVMGT: a Full GPU Virtualization Solution
http://www.linux-kvm.org/images/f/f3/01x08b-KVMGT-a.pdf
* 利用KVMGT-kernel，实现 KVM GPU虚拟化
http://www.99cloud.net/html/2016/jiuzhouyuanchuang_0805/204.html

## AMD MxGPU

AMD MxGPU (Multiuser GPU virtualization)

* http://hexus.net/tech/news/graphics/85988-amd-multiuser-gpu-virtualization-demonstrated-vmworld-2015/
* https://pro.radeon.com/en/solutions/vdi/

好像只支持 VMware ("With support for VMware vSphere® 6.0 and higher") 和 
Citrix ("AMD FirePro™ S-Series cards support Citrix HDX 3D Pro technology")。

<img src="https://pro.radeon.com/wp-content/uploads/sites/2/2017/08/VDI-infographic-07032017-FINAL-1-1-1321x700.png" style="background: #374da0;"></img>

## KVM PCI-Passthrough

* VFIO: A user's perspective
http://www.linux-kvm.org/images/b/b4/2012-forum-VFIO.pdf
* GPU Virtualization with KVM / QEMU
https://medium.com/@calerogers/gpu-virtualization-with-kvm-qemu-63ca98a6a172
* Using GPUs in KVM Virtual Machines
https://arrayfire.com/using-gpus-kvm-virutal-machines/

