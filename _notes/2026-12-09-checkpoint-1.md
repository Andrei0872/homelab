# homelab Questions — Checkpoint 1 (2026-12-09)

_Extracted from conversation since: beginning_

---

## libvirt: URIs, daemons, access

- onto the step 4 from @docs/lab-setup.md . explain what those command actually do. what is 'qemu:///system'?
- why do vms need to start at boot? can i not simply start them once i log into my ubuntu server?
- what is a daemon layout>
- @docs/lab-setup.md#L246-247 -- is this the full command? it seems kvm is missing
- @docs/lab-setup.md#L249-249 -- do i need to close the ssh connection and restart it?
- @docs/lab-setup.md#L249-249 -- why was this necessary?
- is seems libvrt runs in monolothig mode. why?
- why does virsh net-list --all (executed via ssh on the asus machine) lists a defualt entry? i see nowehere int he @lab-setup.md docs where it has been created
- why does libvirt need to be involved when creating the bridge netowkr? i mean, why create the bridge interface via net-create? or, is it really just a convenient wrapper over the more involved linux API for creating network interfaces?

## Repo layout and control from the Mac

- regarding step 5: i should be creating a repo, perhaps named 'homelab', where to keep these files (ibncluding the .xml); what is the standard way of doing this? i need to isntall git on the server, fetch the repo? or how?
- what is the 'deploy playbook'?
- what is a way to test out the changes taht i am about to apply to the server? for instance, if i want to play with the .xml file with different configs.
- ok, so for now we're going with coping from the remote repo. this will i will understand what ansible automates?
- so, i have the homelab repo on my mac. how do I apply the lab-network.xml file from my mac to the asus machine? what is the standard way?@docs/lab-setup.md#L275-275 -- is this how? also, why private repo?
- why not to use libvirt on mac & qemu+ssh directly? sounds easier and i already have ssh set up
- ideally, my homelab repo should be public -- i want to share progress and stuff. what would using Ansible at this point imply? is this the actual sound approach?
- @docs/lab-setup.md#L289-289 -- this should be added to my dotfiles too, right?

## Industry practice

- so, is this the standard pattern used in the industry? -- make it work once, in a very simple way (e.g. having and contrlling everything -- including infra reopository -- from a machine via ssh, and then add ansible, terrform on top)

## Bridges, TAP devices, L2

- @docs/lab-setup.md#L307-307 -- so, this creates a bridge interface? which is essentialyl a virtual (ie non actually physical) switch that will get 10.10.10.1 as its address?
- what are tap devices?
- so, inside the linux kernel, switches can basically be simulated?
- a switch acts at layer 2 of hte OSI stack?

## Testing the lab network (netns fake VM)

- @docs/lab-setup.md#L314-319 -- after this, how do i test the bridge? should i be able to ping 10.10.10.1 from my mac?
- explain these in detail:
  ```
  sudo ip netns add fakevm
  sudo ip link add veth-host type veth peer name veth-vm
  sudo ip link set veth-vm netns fakevm
  sudo ip link set veth-host master virbr-lab up          # plug one end into the bridge
  sudo ip netns exec fakevm ip addr add 10.10.10.99/24 dev veth-vm
  sudo ip netns exec fakevm ip link set veth-vm up
  sudo ip netns exec fakevm ip route add default via 10.10.10.1
  ```
- @docs/lab-setup.md#L307-311 -- so, after running all of these, i should NOT yet be able to ping 10.10.10.1?

## nftables, NAT, conntrack

- @docs/lab-setup.md#L323-323 -- what is a masquerade VM?
- @docs/lab-setup.md#L339-340 -- should this not be deleted before being defined? ie make delete run first.
- @docs/lab-setup.md#L341-345 -- explain a bit more what's going on here
- how packets' relations are established by the conntrack? ie, how does it know that the current packet is part of a larger content or if it marks the end/start?
- in 'ip saddr..', ip refers to the nftable familes? IOW, it acts at the IP (level 3?) stack item?
- @docs/lab-setup.md#L352-352 -- after completing this, i cannot ping gooogle.com from the lab
- what is 1.1.1.1?
- ping -4 -I virbr-lab google.com should not work yet, right? because inbound traffic (e.g. ping response) does not know how to reach the bridge interface. we only configured nftables for outbound traffic. crorect?
- @docs/lab-setup.md#L352-352, so, after this, we have configured outbound (and got both outbound/inbound thanks to conntrack) for VM -> outside world?

## Routing from the Mac

- @docs/lab-setup.md#L362-365 -- is this the standard way?
- @docs/lab-setup.md#L363-363 - why using the .0 (broadcast??) address?
- ok, after running networksetup on mac, why does ping 10.10.10.1 work? is the 192.168.1.132 actually answering and NOT the bridge interface?
