# Active Directory Home Lab

A self-directed home lab simulating a small corporate Windows network environment,
built to develop hands-on skills in Windows Server administration, Active Directory,
networking, and IT support.

## Network Diagram

![Network Diagram](images/network-diagram.png)

---

## Downloads

### [Oracle VirtualBox](https://www.virtualbox.org/wiki/Downloads)

Download the build for Windows hosts.

![Download VirtualBox](images/Screenshot_1.png)

### [VirtualBox Extension Pack](https://www.virtualbox.org/wiki/Downloads)

![Download VirtualBox Extension Pack](images/Screenshot_2.png)

### [Windows Server 2022 Evaluation](https://www.microsoft.com/en-us/evalcenter/evaluate-windows-server-2022)

Download the 64-bit ISO.

![Download Windows Server 2022 Evaluation](images/Screenshot_3.png)
![Download Windows Server 2022 Evaluation](images/Screenshot_4.png)
![Download Windows Server 2022 Evaluation](images/Screenshot_5.png)

### [Windows 11 Enterprise Evaluation](https://www.microsoft.com/en-us/evalcenter/evaluate-windows-11-enterprise)

Download the 64-bit ISO.

![Download Windows 11 Enterprise Evaluation](images/Screenshot_8.png)
![Download Windows 11 Enterprise Evaluation](images/Screenshot_7.png)

---

## Create this folder structure

```text
C:\active-directory-lab\
├── isos\     - save both ISOs here
└── vms\      - VirtualBox will store VM files here
```

![Create active-directory-lab folder](images/create-folder.png)
![Create isos and vms folders](images/create-folder-2.png)

> Tip: Take a VirtualBox snapshot at the end of each Part. If something breaks you can roll back instead of starting over. Right-click the VM in VirtualBox > **Take Snapshot**.

---

## Part 1 - VirtualBox Setup + Windows Server 2022

### Create the DC Virtual Machine

1. VirtualBox > **New**
   - Name: `DC` *(short for Domain Controller, the standard name for the server that runs Active Directory)*
   - Folder: `C:\active-directory-lab\vms\`
   - ISO Image: Windows Server 2022 ISO
   - **Proceed with Unattended Installation:** uncheck this
   - RAM: `2048MB` | CPU: `1` | Disk: `20GB`

   ![Create DC VM](images/Screenshot_10.png)
   ![Create DC VM](images/Screenshot_11.png)
   ![Create DC VM](images/Screenshot_12.png)

2. Before booting  - VM **Settings:**
   - General > Advanced > Shared Clipboard + Drag'n'Drop: **Bidirectional**
   - Network > Adapter 1: **NAT**
   - Network > Adapter 2: Enable > **Internal Network** > Name: `intnet`

   ![DC VM Settings](images/Screenshot_13.png)
   ![DC VM Settings](images/Screenshot_14.png)

3. Settings > **Storage** > click the optical drive (disc icon) > confirm the ISO is attached > if empty: disc icon on the right > **Choose a disk file** > select the ISO *(VirtualBox 7 sometimes drops the ISO even after you selected it in the wizard)*

### Install Windows Server 2022

1. Start the VM
2. Select language/region > Next
3. Choose **Windows Server 2022 Standard Evaluation (Desktop Experience)**
   > Desktop Experience = GUI. Don't pick the non-GUI version.
4. Accept licence > **Custom install** > select unallocated drive > Next
5. Let it install and reboot  - don't touch anything until complete
6. Set Administrator password when prompted *(write it down - use one consistent lab password)*
7. Log in: VirtualBox toolbar > `Input > Keyboard > Insert Ctrl+Alt+Del`

![Windows Server 2022 Installation](images/Screenshot_16.png)
![Windows Server 2022 Installation](images/Screenshot_18.png)
![Windows Server 2022 Installation](images/Screenshot_20.png)
![Windows Server 2022 Installation](images/Screenshot_22.png)

### Install VirtualBox Guest Additions

Fixes mouse/keyboard lag inside the VM.

1. VirtualBox menu > `Devices > Insert Guest Additions CD Image`
2. Inside VM: File Explorer > This PC > CD Drive > run `VBoxWindowsAdditions-amd64.exe`
3. Next > Next > **Install** > wait for it to finish > on the final screen select **"I want to manually reboot later"** > Finish *(this lets VirtualBox unmount the ISO cleanly before the reboot)*
4. Inside the VM: Start > Power > **Shut down** (always use this, not VirtualBox's Stop/Reset), then start the VM again

![Install VirtualBox Guest Additions](images/Screenshot_23.png)
![Install VirtualBox Guest Additions](images/Screenshot_24.png)
![Install VirtualBox Guest Additions](images/Screenshot_25.png)

### Rename the PC

Right-click Start > System > Rename this PC > `DC` > Restart

![DC VM running with Windows Server desktop](images/Screenshot_26.png)

---

## Part 2  - NIC Configuration + Active Directory + DNS

### Identify and Configure NICs

The DC has two adapters  - one for internet (NAT), one for the internal lab network.

1. Right-click network icon (taskbar) > Open Network & Internet Settings > Change adapter options

   ![x](images/Screenshot_27.png)
   ![x](images/Screenshot_28.png)

2. Right-click each adapter > Status > Details
   - Adapter **without** an IPv4 Default Gateway = rename it to `INTERNAL`
   - Adapter **with** a Default Gateway = rename it to `INTERNET`

   ![x](images/Screenshot_29.png)

3. Right-click `INTERNAL` > Properties > Internet Protocol Version 4 > Properties:
   - IP address: `172.16.0.1`
   - Subnet mask: `255.255.255.0`
   - Default gateway: *(leave blank  - internet routing is handled by the NAT adapter)*
   - Preferred DNS server: `172.16.0.1`

   ![x](images/Screenshot_30.png)

### Install Active Directory Domain Services

1. Server Manager > **Add roles and features** > Next > Next > Next
2. Select **Active Directory Domain Services** > Add Features > Next > Next > Next > Install

   ![x](images/Screenshot_31.png)
   ![x](images/Screenshot_32.png)
   ![x](images/Screenshot_33.png)
   ![x](images/Screenshot_34.png)

### Promote to Domain Controller

1. Server Manager > flag icon (top right) > **Promote this server to a domain controller**
2. **Add a new forest** > Root domain name: `corp.local` > Next
3. Set DSRM password *(use lab password)* > Next through all > Install
4. Server restarts automatically - log back in as `CORP\Administrator`

   ![x](images/Screenshot_35.png)
   ![x](images/Screenshot_36.png)
   ![x](images/Screenshot_37.png)
   ![x](images/Screenshot_38.png)

### Create a Dedicated Admin Account

Best practice - don't use the built-in Administrator account day-to-day.

1. Start > **Active Directory Users and Computers**
2. Right-click `corp.local` > New > **Organizational Unit** > name: `ADMINS`
3. Right-click `ADMINS` > New > **User**
   - User logon name: `adm-stanley` *(adm- prefix = standard admin naming convention)*
4. Set password > **Password never expires** *(lab only)* > Next > Finish
5. Right-click user > Properties > **Member Of** > Add > type `Domain Admins` > Check Names > OK
6. Sign out > sign in as `CORP\adm-stanley`

   ![x](images/Screenshot_39.png)
   ![x](images/Screenshot_40.png)
   ![x](images/Screenshot_41.png)
   ![x](images/Screenshot_42.png)
   ![x](images/Screenshot_43.png)
   ![x](images/Screenshot_44.png)
   ![x](images/Screenshot_45.png)
   ![x](images/Screenshot_46.png)
   ![x](images/Screenshot_48.png)
   ![x](images/Screenshot_49.png)

---

## Part 3  - RAS/NAT + DHCP

### Remote Access Services / NAT

1. Server Manager > **Add roles and features** > Click Next until Server Roles. Then click and add Remote Access > **Remote Access** > check **DirectAccess and VPN (RAS)** + **Routing** > Add Features > Install

   ![x](images/Screenshot_50.png)
   ![Remote Access Role](images/Screenshot_51.png)
   ![RAS Role Services](images/Screenshot_52.png)

2. Server Manager > Tools > **Routing and Remote Access**

   ![RAS Routing Service](images/Screenshot_53.png)

3. Right-click `DC` > **Configure and Enable Routing and Remote Access** > Next > **NAT** > Next

   ![x](images/Screenshot_54.png)

4. Select `INTERNET` > Next > Finish

   ![x](images/Screenshot_55.png)

The icons should now show green.

### DHCP Server

1. Server Manager > **Add roles and features** > **DHCP Server** > Install

   ![x](images/Screenshot_56.png)
   ![x](images/Screenshot_57.png)

2. Tools > **DHCP** > expand `dc.corp.local` > right-click **IPv4** > **New Scope**

   ![x](images/Screenshot_58.png)
   ![x](images/Screenshot_59.png)

3. Configure:
   - Name: `172.16.0.100-200`
   - Start IP: `172.16.0.100` | End IP: `172.16.0.200`
   - Length: `24` | Subnet mask: `255.255.255.0`
   - Skip the **Add Exclusions** screen > Next
   - Lease: `8 days`
   - Default gateway: `172.16.0.1` > Add

   ![x](images/Screenshot_60.png)
   ![x](images/Screenshot_61.png)
   ![x](images/Screenshot_62.png)
   ![x](images/Screenshot_63.png)
   ![x](images/Screenshot_64.png)
   ![x](images/Screenshot_65.png)

4. When the wizard asks for DNS servers, confirm `172.16.0.1` is listed - add it manually if not > next

5. Activate scope > right-click `dc.corp.local` > **Authorize** > **Refresh**

   ![x](images/Screenshot_66.png)

6. IPv4 should show green
   ![x](images/Screenshot_67.png)

---

## Part 4  - PowerShell User Automation + Client VM

### Create AD Users with PowerShell

1. Copy `employees.txt` and `Create-Users.ps1` from this repo to the DC Desktop

   ![x](images/Screenshot_68.png)

**Run the script:**

1. Start > right-click **Windows PowerShell ISE** > Run as Administrator

   ![x](images/Screenshot_69.png)

2. File > Open > `Create-Users.ps1`

3. In the console pane (bottom): `Set-ExecutionPolicy Unrestricted` > Yes to All

   ![x](images/Screenshot_70.png)

4. `cd 'C:\Users\adm-stanley\Desktop'`

   ![x](images/Screenshot_72.png)

5. Click the green **Play** button

Watch users populate in green.

   ![x](images/Screenshot_73.png)

**Verify:** Active Directory Users and Computers > Refresh > `Employees` OU should contain all users

   ![x](images/Screenshot_74.png)

### Set Up the Client VM (Windows 11 Enterprise)

1. VirtualBox > **New**  - uncheck **Proceed with Unattended Installation**, then configure:
   - Name: `CLIENT1` | Folder: `C:\active-directory-lab\vms\` | ISO: Windows 11 Enterprise ISO
   - RAM: `4096MB` | CPU: `2` | Disk: `20GB`

   ![x](images/Screenshot_77.png)
   ![x](images/Screenshot_86.png)
   ![x](images/Screenshot_79.png)

2. VM **Settings:**
   - General > Advanced > Shared Clipboard + Drag'n'Drop: **Bidirectional**
   - Network > Adapter 1: **Internal Network** > `intnet` *(no second NIC  - CLIENT1 gets internet via the DC's NAT)*
   - System > Motherboard > **Enable EFI**
   - System > **TPM**: `v2.0` *(both required for Windows 11)*

   ![x](images/Screenshot_76.png)

3. Start the VM: immediately click inside the VM window and **press any key** when you see "Press any key to boot from CD or DVD......" *(this prompt disappears in ~2 seconds)*

4. Install Windows 11:
   - When prompted for a product key > **I don't have a product key**

   ![x](images/Screenshot_85.png)
   ![x](images/Screenshot_87.png)
   ![x](images/Screenshot_88.png)

   - Select **Windows 11 Enterprise** > Accept licence > **Custom install** > select unallocated drive > Next

   ![x](images/Screenshot_89.png)
   ![x](images/Screenshot_90.png)
   ![x](images/Screenshot_91.png)
   ![x](images/Screenshot_92.png)

   - After reboot, on the network screen: **I don't have internet** > **Continue with limited setup**

   ![x](images/Screenshot_96.png)

   - Username: `User` | Password: skip | Privacy: No to all

   ![x](images/Screenshot_97.png)
   ![x](images/Screenshot_98.png)

### Install VirtualBox Guest Additions on CLIENT1

Same steps as the DC  - see **Part 1 > Install VirtualBox Guest Additions**.

   ![x](images/Screenshot_99.png)

### Join CLIENT1 to the Domain

1. Settings > System > About > Advanced system settings > Computer Name > Change

   ![x](images/Screenshot_101.png)

2. Computer name: `CLIENT1` | Member of Domain: `corp.local` > OK

   ![x](images/Screenshot_102.png)

3. Enter `adm-stanley` credentials when prompted > Restart

**Verify:**

1. Login screen > **Other user** > log in as any Employees OU account (password: `Password1`  - set by the script)

   ![x](images/Screenshot_104.png)

2. Open CMD > `ipconfig`  - confirm:
   - IPv4: `172.16.0.1xx` (within DHCP scope)
   - Default gateway: `172.16.0.1`
   - DNS server: `172.16.0.1`

3. `ping corp.local` > should resolve and reply

   ![x](images/Screenshot_106.png)

---

## Part 5  - VPN (Remote Access)

Simulates a remote worker connecting to the corporate network from outside. RAS is already installed from Part 3  - this extends it to accept inbound VPN connections.

### Switch DC to Bridged Networking

NAT blocks inbound connections  - the host can't reach the DC to start a VPN. Bridged mode gives the DC a real LAN IP so the host can connect to it.

> Adapter 2 (internal network) is unaffected  - CLIENT1, DHCP, and AD continue to work.

1. Shut down the DC VM
2. VirtualBox > DC Settings > Network > Adapter 1: change **NAT** > **Bridged Adapter**
3. Start DC VM
4. Open CMD on DC > `ipconfig` > note the INTERNET NIC's new IP (e.g. `192.168.1.x`)  - you'll need this to connect

   ![x](images/Screenshot_107.png)
   ![x](images/Screenshot_108.png)

### Rebuild RRAS Config for Bridged Networking

Switching Adapter 1 from NAT to Bridged invalidates the existing RRAS configuration  - opening Properties will throw a "previous configuration is invalid" error. You need to tear down and rebuild RRAS before proceeding.

1. Server Manager > Tools > **Routing and Remote Access**
2. Right-click `DC` > **Disable Routing and Remote Access** > Yes

   ![x](images/Screenshot_110.png)

3. Right-click `DC` > **Configure and Enable Routing and Remote Access** > Next > **Custom configuration**

   ![x](images/Screenshot_111.png)

4. Check both **VPN access** and **NAT** > Next > Finish > **Start service**

   ![x](images/Screenshot_112.png)

### Verify VPN is Enabled on the DC

1. Right-click `DC` > **Properties** > **General** tab
2. Confirm **Remote access server (IPv4)** is checked  > the RRAS rebuild in the previous step enables this automatically. IPv6 being off is fine.

   ![x](images/Screenshot_109.png)

### Configure the IP Pool for VPN Clients

VPN clients need an IP on the internal network when they connect.

1. Right-click `DC` > **Properties** > **IPv4** tab
2. Select **Static address pool** > **Add**:
   - Start: `172.16.0.201` | End: `172.16.0.210` *(outside the DHCP scope .100–.200 to avoid conflicts)*
3. OK

   ![x](images/Screenshot_113.png)

### Verify VPN Ports

1. In RRAS > expand `DC` > right-click **Ports** > **Properties**
2. Select **WAN Miniport (PPTP)** > **Configure**
3. Confirm **Remote access connections (inbound only)** is checked and Maximum ports is `5`

   ![x](images/Screenshot_114.png)

### Allow a User to Connect via VPN

1. Active Directory Users and Computers > expand `corp.local` > `ADMINS` > find your admin account
2. Right-click > **Properties** > **Dial-in** tab
3. Network Access Permission > **Allow access** > OK

   ![x](images/Screenshot_115.png)

### Connect from the Host Machine (Windows 11)

1. Settings > Network & Internet > **VPN** > **Add VPN**
2. Configure:
   - VPN provider: `Windows (built-in)`
   - Connection name: `Corp VPN`
   - Server name or address: `<DC's bridged IP from earlier>`
   - VPN type: **PPTP**
3. **Save** > **Connect** > enter `adm-stanley` credentials

   ![x](images/Screenshot_116.png)

### Verify

1. On the host: open CMD > `ipconfig` > confirm a new VPN adapter with IP in `172.16.0.201-210` range
2. `ping 172.16.0.1` > DC should reply
3. On DC: RRAS > **Remote Access Clients** > should show the active connection

   ![x](images/Screenshot_119.png)
   ![x](images/Screenshot_120.png)
   ![x](images/Screenshot_121.png)

> PPTP is not used in production (weak encryption) but is the simplest protocol to configure for lab purposes. In a real environment you'd use L2TP/IPsec or SSTP with a certificate.

---

## Part 6  - Group Policy

Group Policy lets admins enforce settings across all machines and users from a central
location  - a core part of enterprise Windows administration.

1. Server Manager > Tools > **Group Policy Management**
2. Expand: Forest > Domains > `corp.local`

### GPO 1  - Password Policy

1. Right-click `corp.local` > **Create a GPO in this domain** > Name: `Password Policy`
2. Right-click > **Edit**
3. Computer Configuration > Policies > Windows Settings > Security Settings > Account Policies > **Password Policy**
   - Minimum password length: `8`
   - Password must meet complexity requirements: `Enabled`
   - Maximum password age: `90 days`

   ![x](images/Screenshot_122.png)
   ![x](images/Screenshot_123.png)

### GPO 2  - Restrict Control Panel (Employees)

1. Right-click `Employees` OU > **Create a GPO** > Name: `Restrict Employees`
2. Edit > User Configuration > Policies > Administrative Templates > Control Panel
3. **Prohibit access to Control Panel and PC settings** > **Enabled**

   ![x](images/Screenshot_124.png)
   ![x](images/Screenshot_125.png)

### Apply and Verify

On CLIENT1 (logged in as an Employees OU user):

1. Open CMD > `gpupdate /force`
2. Try to open Control Panel > should be blocked

   ![x](images/Screenshot_126.png)
   ![x](images/Screenshot_127.png)
