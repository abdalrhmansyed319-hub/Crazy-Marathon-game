"""CPU skin-based, rotation-only foot-target solver for review motion.

No root translation, mesh, skin, or original file modification. This solver
minimizes sampled sole errors; it does not constitute visual approval or true
runtime IK. Coordinates are source glTF space, and +Z faces the character.
"""
import math
import numpy as np
from scipy.optimize import least_squares
import rig_probe
import toast_pipeline as gltf


class FootSolver:
    def __init__(self, doc, binary, mapping, side):
        self.doc=doc; self.nodes=doc['nodes']; self.parents={c:i for i,n in enumerate(self.nodes) for c in n.get('children',[])}
        self.joints=doc['skins'][0]['joints']; names={n['name']:i for i,n in enumerate(self.nodes)}
        self.chain=[names[x] for x in (('Bone_010','Bone_009','Bone_008','Bone_007') if side>0 else ('Bone_015','Bone_014','Bone_013','Bone_012'))]
        axes={x['node_index']:x['local_xyz_axes_world_unit'] for x in mapping['joints']}
        self.local_axes={i:np.array([axes[i][k][0] for k in range(3)]) for i in self.chain}
        attrs=doc['meshes'][0]['primitives'][0]['attributes']; p=np.asarray(gltf.accessor(doc,binary,attrs['POSITION']),dtype=np.float64)
        # Keep a stable distributed sample of both toe and heel sole vertices.
        mask=(p[:,1]<0.012)&(p[:,0]*side>0.08); selected=np.flatnonzero(mask)
        if len(selected)>240:selected=selected[np.linspace(0,len(selected)-1,240,dtype=int)]
        self.rest=p[selected]; self.points=np.c_[self.rest,np.ones(len(selected))]
        indices=np.asarray(gltf.accessor(doc,binary,attrs['JOINTS_0']))[selected]
        weights=np.asarray(gltf.accessor(doc,binary,attrs['WEIGHTS_0']),dtype=np.float64)[selected]
        self.weights=[np.sum(np.where(indices==i,weights,0),axis=1) for i in range(len(self.joints))]
        self.active=[i for i,w in enumerate(self.weights) if np.max(w)>1e-7]
        self.bind=[np.array(x).reshape((4,4),order='F') for x in gltf.accessor(doc,binary,doc['skins'][0]['inverseBindMatrices'])]
        self.front=self.rest[:,2]>np.median(self.rest[:,2]);self.rear=~self.front
        self.neutral=self.positions(np.zeros(4))

    def positions(self, angles):
        cache={}; angles_by_node=dict(zip(self.chain,angles))
        def world(i):
            if i not in cache:
                node=dict(self.nodes[i]);
                if i in angles_by_node:
                    q=node.get('rotation',[0,0,0,1]); norm=math.sqrt(sum(x*x for x in q));q=[x/norm for x in q]
                    axis=self.local_axes[i];axis=axis/np.linalg.norm(axis); h=math.radians(angles_by_node[i])*0.5
                    node['rotation']=gltf.mul(q,(*list(axis*math.sin(h)),math.cos(h)))
                local=rig_probe.transform(node);cache[i]=world(self.parents[i])@local if i in self.parents else local
            return cache[i]
        total=np.zeros((len(self.points),4))
        for j in self.active: total+=self.weights[j][:,None]*((world(self.joints[j])@self.bind[j]@self.points.T).T)
        return total[:,:3]

    def solve(self, displacement_z, lift, previous):
        def residual(a):
            delta=self.positions(a)-self.neutral
            # Sole preservation, requested stride/lift, smoothness and restrained rotations.
            return np.r_[(delta[:,2].mean()-displacement_z)*80,
                         (delta[:,1].mean()-lift)*110,
                         (delta[self.front,1].mean()-delta[self.rear,1].mean())*110,
                         np.minimum(delta[:,1]-lift+0.002,0)*3,
                         (a-previous)*0.0025, a*0.0007]
        solution=least_squares(residual, previous, bounds=(-20,20), max_nfev=32, ftol=1e-7, xtol=1e-7, gtol=1e-7)
        return solution.x


def gait_target(phase, stride, lift):
    # Constant-speed in-place rearward stance; smooth lifted return swing.
    phase=phase%1.0; stance=0.58
    if phase<stance:
        return stride*(0.5-phase/stance),0.0
    u=(phase-stance)/(1.0-stance); smooth=u*u*(3-2*u)
    return stride*(-0.5+smooth),lift*math.sin(math.pi*u)**2
