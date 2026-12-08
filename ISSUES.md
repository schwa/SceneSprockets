# ISSUES.md

---

## 1: Scene is too dark — crank up lighting

+++
status: closed
priority: high
kind: bug
created: 2026-04-14T19:38:13Z
updated: 2026-04-14T19:39:49Z
closed: 2026-04-14T19:39:49Z
+++

Everything renders very dark. Increase ambient light, light intensities, and material ambient values.

- `2026-04-14T19:39:49Z`: Increased ambient light, light intensities, and material ambient/specular values.

---

## 2: Add interactive camera support from Interaction3D

+++
status: closed
priority: high
kind: feature
created: 2026-04-14T19:38:16Z
updated: 2026-04-14T19:40:52Z
closed: 2026-04-14T19:40:52Z
+++

Integrate the Interaction3D package's interactive camera modifier so the user can orbit/pan/zoom the camera in the demo.

- `2026-04-14T19:40:52Z`: Added Interaction3D import and .interactiveCamera(cameraMatrix:) modifier. Camera matrix is now a @State driving the view/camera matrices for the render pass.

---

## 3: Add NavigationSplitView with scene outline sidebar

+++
status: closed
priority: high
kind: feature
created: 2026-04-14T19:38:20Z
updated: 2026-04-14T19:39:52Z
closed: 2026-04-14T19:39:52Z
+++

Wrap the demo render view in a NavigationSplitView. Put a scene graph outline (tree of nodes with icons for mesh/light/camera/empty) in the sidebar.

- `2026-04-14T19:39:52Z`: Added NavigationSplitView with SceneOutlineView sidebar showing node tree with icons for mesh/light/camera/empty.

---

## 4: Move demo scene creation into a reusable package

+++
status: closed
priority: medium
kind: feature
created: 2026-04-14T19:39:20Z
updated: 2026-04-14T19:53:52Z
closed: 2026-04-14T19:53:52Z
+++

Extract the demo scene setup (makeScene) into the MetalSprocketsSceneGraphDemoSupport package (or a new package) so it can be reused by other projects.

- `2026-04-14T19:53:52Z`: Moved demo scene creation (makeDemoScene) into MetalSprocketsSceneGraphDemoSupport target in root Package.swift. Removed old Demo/Packages/MetalSprocketsSceneGraphDemoSupport local package.

---

## 5: Move RenderPass into a separate reusable target

+++
status: closed
priority: medium
kind: feature
created: 2026-04-14T19:40:18Z
updated: 2026-04-14T19:53:52Z
closed: 2026-04-14T19:53:52Z
+++

Extract the BlinnPhong RenderPass rendering code into a new target that depends on the main MetalSprocketsSceneGraph target, so other projects can reuse the scene graph rendering pipeline without duplicating it.

- `2026-04-14T19:53:52Z`: Extracted BlinnPhong render pass into MetalSprocketsSceneGraphRenderer target with renderBlinnPhongSceneGraph() public function. Returns AnyElement for use in RenderView closures.

---

## 6: Add editor/inspector for tapped nodes

+++
status: closed
priority: medium
kind: feature
created: 2026-04-14T19:42:12Z
updated: 2026-04-14T20:14:27Z
closed: 2026-04-14T20:14:27Z
+++

When a node is selected in the scene outline sidebar, show an inspector panel with editable properties (transform, material, light params, etc.).

- `2026-04-14T20:14:27Z`: Added NodeInspectorView as trailing inspector panel. Shows general info, transform matrix, and content-specific sections (light color/intensity, mesh material properties with color swatches, camera projection).

---

## 7: Remove MetalSprockets from target names

+++
status: closed
priority: low
kind: enhancement
labels: effort:xs, area:build
created: 2026-04-14T20:11:34Z
updated: 2026-10-11T21:28:29Z
closed: 2026-10-11T21:28:29Z
+++

Shorten target names by dropping the MetalSprockets prefix (e.g. MetalSprocketsSceneGraphRenderer → SceneGraphRenderer, MetalSprocketsSceneGraphDemoSupport → SceneGraphDemoSupport).

- `2026-10-11T21:28:29Z`: Won't fix: prefix matches sibling packages (MetalSprocketsAddOns etc.) and a bare SceneGraph module would collide with the SceneGraph type.

---

## 8: renderBlinnPhongSceneGraph should be an Element type

+++
status: closed
priority: medium
kind: enhancement
created: 2026-04-14T20:14:19Z
updated: 2026-04-14T20:20:07Z
closed: 2026-04-14T20:20:07Z
+++

Refactor renderBlinnPhongSceneGraph from a free function into a proper MetalSprockets Element struct containing a RenderPass. This would make it composable within the MetalSprockets DSL.

- `2026-04-14T20:20:07Z`: Refactored into BlinnPhongSceneGraphElement struct conforming to Element protocol. Contains RenderPass in its body property. Old free function removed.

---

## 9: Renderer assumes all meshes share the first mesh's vertex descriptor

+++
status: closed
priority: high
kind: bug
labels: effort:m, area:renderer
created: 2026-05-14T15:57:05Z
updated: 2026-10-11T21:36:06Z
closed: 2026-10-11T21:36:06Z
+++

BlinnPhongSceneGraphElement passes `firstMesh.mesh.vertexDescriptor` to the render pipeline, but then draws every mesh through that single pipeline. If any other mesh in the scene has a different attribute layout (e.g. textured vs untextured, different normal format, separate-buffer layout), Metal will either fetch garbage or fail to compile the pipeline.

Repro: add one mesh with normals + texcoords and another with only positions to the same SceneGraph — only the first descriptor wins.

Options:
- Group meshes by vertex descriptor and emit one pipeline per group.
- Require a canonical descriptor and assert/convert on insertion.
- Build a union descriptor and ensure all meshes conform.

---

## 10: SceneGraph.Node mutability is unsafe and ergonomically weak

+++
status: closed
priority: medium
kind: enhancement
labels: effort:m, area:scenegraph
created: 2026-05-14T15:57:11Z
updated: 2026-10-12T15:03:18Z
closed: 2026-10-12T15:03:18Z
+++

`SceneGraph.Node` is a class with mutable `parent`/`children` that callers mutate by hand. Risks:

- No cycle detection (a node can become its own ancestor).
- `parent` and `children` can desync because both are set manually at call sites.
- No reparenting/remove helpers — every demo redefines `addChild`.

Consider:
- `addChild(_:)` / `removeFromParent()` API on Node that maintains invariants.
- Make `parent` weak and read-only from outside.
- Optional debug assertions for cycles.

---

## 11: No frustum culling, sorting, or instancing in renderer

+++
status: closed
priority: medium
kind: feature
labels: effort:l, area:renderer
created: 2026-05-14T15:57:17Z
updated: 2026-10-12T15:06:48Z
closed: 2026-10-12T15:06:48Z
+++

BlinnPhongSceneGraphElement draws every mesh entry in traversal order with no:

- Frustum culling (bounds vs camera frustum).
- Sort by material/pipeline (state thrash) or front-to-back (overdraw).
- Opaque vs transparent split.
- Instancing for repeated meshes (e.g. the physics demo stacks 15 identical crates — 15 draw calls).

For non-trivial scenes this is the difference between toy and usable.

- `2026-10-11T21:31:54Z`: MetalSprocketsPBR already does culling, batching and merging, so the PBR path (#26) gets these mostly for free. This issue is now about the Blinn-Phong renderer and about renderer-independent inputs: bounds (#28) and instancing data on the graph.
- `2026-10-12T15:06:48Z`: Done: frustum culling and front-to-back sorting in the Blinn-Phong renderer (PBR already culls). Instancing and opaque/transparent split moved to #32.

---

## 12: castsShadow/receivesShadow flags are dead metadata

+++
status: closed
priority: medium
kind: bug
labels: effort:l, area:renderer
created: 2026-05-14T15:57:22Z
updated: 2026-10-13T21:24:15Z
closed: 2026-10-13T21:24:15Z
+++

`SceneGraph.Node.Content.mesh` carries `castsShadow` / `receivesShadow` flags, and `SceneGraph` exposes `shadowCasters()` / `shadowReceivers()`, but the renderer (BlinnPhongSceneGraphElement) doesn't implement a shadow pass. The flags currently do nothing.

Either:
- Implement a shadow pass (depth-only pre-pass per shadow-casting light, sampled in fragment shader), or
- Remove the flags + helpers until the feature exists, so the API doesn't lie.

- `2026-10-11T21:31:55Z`: PBR has its own approach to lighting; decide whether shadows are per-renderer or a shared scene graph feature.
- `2026-10-11T21:43:47Z`: Looked at both options. MetalSprocketsPBR has no shadow support at all, and the Blinn-Phong path would need AddOns' ShadowMapTechnique wired into BlinnPhongMaterialRenderer plus shader sampling. So implementing means shadow work in two renderers (one in another repo); removing the flags is an API decision. Punting: needs a product call. Unblocker: choose (a) remove castsShadow/receivesShadow and shadowCasters()/shadowReceivers() until a shadow feature exists, or (b) keep them and implement shadows, Blinn-Phong first via ShadowMapTechnique, PBR later.
- `2026-10-12T15:21:28Z`: Decision: deferred. Revisit when a shadow feature is planned.
- `2026-10-13T21:24:15Z`: Implemented renderer-agnostic shadow maps: SceneGraphShadows (directional lights, castsShadow honored) + AddOns ShadowMaskPass in screen space; SceneView(shadows:) configures the drawable. Test renders a box over a floor offscreen and checks the shadowed spot darkens (and does not for castsShadow: false). Not verified in the app. receivesShadow still ignored; filed follow-up.

---

## 13: Support multiple material types and renderers per scene

+++
status: closed
priority: high
kind: enhancement
labels: effort:l, area:renderer
created: 2026-05-14T15:57:27Z
updated: 2026-10-11T21:39:14Z
closed: 2026-10-11T21:39:14Z
+++

meshNodes(withMaterial:) filters by one concrete material type, and BlinnPhongSceneGraphElement only draws BlinnPhongMaterial. The scene graph should support several material families (Blinn-Phong, PBR, and more later) in one scene.

Want:
- A material protocol that each renderer family conforms to.
- A SceneGraph element that partitions mesh nodes by material family in one traversal and runs each family's renderer, sharing camera, lights and depth.
- Adding a new family should not need changes to the scene graph core.

Blocks mixed scenes for #26 (PBR renderer).

---

## 14: Traversal allocates arrays every frame

+++
status: closed
priority: low
kind: enhancement
labels: effort:m, area:scenegraph
created: 2026-05-14T15:57:33Z
updated: 2026-10-12T15:17:11Z
closed: 2026-10-12T15:17:11Z
+++

`nodesWithWorldTransforms`, `meshNodes`, `lightNodes`, `cameraNodes` all allocate fresh `[(...)]` arrays per call. The renderer calls several of these per frame.

For a static scene graph this is wasted work and GC pressure. Options:

- Visitor APIs that don't materialize arrays.
- Cached flattened views invalidated on graph mutation.
- A dirty-flag world-transform cache so unchanged subtrees aren't re-multiplied each frame.

- `2026-10-11T21:31:55Z`: Related: #29 (change tracking).
- `2026-10-12T15:17:10Z`: Done: meshEntries/lightNodes/cameraNodes now share one traversal, cached by revision (#29), so static scenes do no traversal per frame and a frame's queries do one. Not done: per-subtree world-transform caching; any transform change still re-walks the whole graph. File separately if profiling shows it matters.

---

## 15: Node animation clips

+++
status: closed
priority: medium
kind: feature
labels: area:animation, effort:l
created: 2026-05-14T15:57:38Z
updated: 2026-10-12T15:08:11Z
closed: 2026-10-12T15:08:11Z
+++

SceneGraph supports static transforms only. Add format-neutral animation data: clips with channels that target node translation/rotation/scale (#20) and morph weights (#21), with step/linear/cubic interpolation, plus a player that samples a clip into the graph.

The glTF package already has this logic (GLTFAnimation, GLTFAnimationController, GLTFAnimationStateMachine). Move what glTF needs here as generic types, so other loaders can use it. Do not try to cover USD's animation features yet.

Skins: #30. Morph targets: #21.

- `2026-10-11T21:27:49Z`: Morph targets are also tracked separately in #21.

---

## 16: Load glTF into a SceneGraph

+++
status: closed
priority: high
kind: feature
labels: area:assets, effort:l
created: 2026-05-14T15:57:43Z
updated: 2026-10-13T20:37:09Z
closed: 2026-10-13T20:37:09Z
+++

Every scene is hand-built in code. Make MetalSprocketsGLTF able to produce a SceneGraph (nodes, TRS transforms, meshes with per-submesh PBR materials, lights, cameras, skins, morph weights, animations), so glTF scenes can be edited in code and rendered with the scene graph renderers.

Keep the scene graph format-neutral: no glTF types in this repo. The glue lives in the GLTF package or a small adapter target. See MetalSprocketsGLTF #121.

USD/USDZ: #31.

Depends on #19, #20, #26.

\- `2026-10-12T15:11:47Z`: Investigated; punting for design decisions that span repos. Scene graph side is ready (#19 per-submesh materials, #20 TRS, #26 PBR, #15 clips, #21 morphs, #30 skins).

Findings:
- GLTFAnimationClip.Channel/Target are internal, so an adapter outside MetalSprocketsGLTF cannot read animations. The adapter has to live in the GLTF package (new target, e.g. MetalSprocketsGLTFSceneGraph, depending on ../MetalSprocketsSceneGraph) or GLTF has to make those public.
- Geometry: GLTFAsset.meshes holds PBRModel.Primitives in merged buffers (baseVertex/indexStart, no per-primitive buffers). Plan: copy each glTF mesh into one MetalMesh, one submesh per primitive (rebased indices, per-submesh PBRSceneMaterial from asset.materials), and concatenate skin vertices and morph deltas into Node.skinVertices / Node.morphTargets.
- Lights/cameras: map KHR_lights_punctual per node (node.punctualLight) to scene graph Light, and glTF cameras to Camera(PerspectiveProjection). Orthographic cameras have no scene graph equivalent yet.

Unblocker: confirm (1) the adapter goes in MetalSprocketsGLTF as a new target and I may commit there, and (2) the one-MetalMesh-per-glTF-mesh mapping.

- `2026-10-12T15:21:28Z`: Decisions: adapter lives in MetalSprocketsSceneGraph (not GLTF); one MetalMesh per glTF mesh, one submesh per primitive.
- `2026-10-12T15:24:17Z`: Upstream: MetalSprocketsGLTF #153 (expose animation channels). Geometry, materials, hierarchy, skins and morphs can be loaded before that lands; animations wait for #153.
- `2026-10-13T20:37:09Z`: Added MetalSprocketsSceneGraphGLTF: GLTFAsset.makeSceneGraph(device:) loads hierarchy/TRS, one MetalMesh per glTF mesh (submesh per primitive, PBRSceneMaterial per primitive), perspective cameras, KHR_lights_punctual, skins, morph targets/weights, node animation channels. Not mapped: EXT_mesh_gpu_instancing, KHR_node_visibility, orthographic cameras, pointer animation channels (reported in warnings).

---

## 17: No tests for SceneGraph or renderer

+++
status: closed
priority: medium
kind: task
labels: effort:m, area:testing
created: 2026-05-14T15:57:47Z
updated: 2026-10-12T15:14:17Z
closed: 2026-10-12T15:14:17Z
+++

Verify and add coverage:

- Traversal order and accumulated world transforms.
- Material-typed filtering in `meshNodes(withMaterial:)`.
- Camera/light queries.
- Node parent/child invariants (once issue #10 lands).
- Snapshot or hash-of-render tests for BlinnPhongSceneGraphElement against a known scene.

---

## 18: Documentation is sparse

+++
status: closed
priority: low
kind: documentation
labels: effort:m, area:docs
created: 2026-05-14T15:57:54Z
updated: 2026-10-12T15:17:56Z
closed: 2026-10-12T15:17:56Z
+++

Public types (`SceneGraph`, `SceneGraph.Node`, `Light`, `Camera`, `BlinnPhongSceneGraphElement`) have minimal or no doc comments. Add:

- DocC comments on every public symbol.
- A README / DocC article covering: building a scene graph, attaching cameras/lights, rendering with BlinnPhongSceneGraphElement, current limitations.

---

## 19: Materials attach per node, not per submesh

+++
status: closed
priority: high
kind: enhancement
labels: effort:m, area:scenegraph
created: 2026-10-11T21:26:55Z
updated: 2026-10-11T21:37:29Z
closed: 2026-10-11T21:37:29Z
+++

Node.Content.mesh holds one material for the whole MetalMesh. glTF (and most formats) assign a material per primitive/submesh, so multi-material meshes can't be represented without splitting into child nodes.

- `2026-10-11T21:31:55Z`: Needed by #16 (glTF primitives each have their own material) and #26.

---

## 20: Node transform is a raw matrix with no TRS form

+++
status: closed
priority: medium
kind: enhancement
labels: effort:s, area:scenegraph
created: 2026-10-11T21:26:55Z
updated: 2026-10-12T15:02:08Z
closed: 2026-10-12T15:02:08Z
+++

Node.transform is a float4x4 only. Animation systems (glTF channels target translation/rotation/scale separately) need decomposed TRS, and editing rotation/scale from a matrix is lossy.

- `2026-10-11T21:31:55Z`: Needed by #15 (animation channels target T/R/S separately).

---

## 21: No morph target support

+++
status: closed
priority: medium
kind: feature
labels: effort:l, area:animation
created: 2026-10-11T21:26:55Z
updated: 2026-10-12T15:09:18Z
closed: 2026-10-12T15:09:18Z
+++

Meshes have no blend shape/morph target data or per-node weights. Needed for glTF morph targets. Related to #15.

- `2026-10-11T21:27:49Z`: Overlaps with the morph-target bullet in umbrella #15.
- `2026-10-11T21:31:55Z`: Scope: blend-shape data on meshes and weights on nodes, format-neutral, enough for glTF morph targets. Animated by #15.

---

## 22: Renderer hardcodes uint32 indices and triangle primitives

+++
status: closed
priority: medium
kind: bug
labels: effort:s, area:renderer
created: 2026-10-11T21:26:55Z
updated: 2026-10-12T15:01:04Z
closed: 2026-10-12T15:01:04Z
+++

BlinnPhongSceneGraphElement draws every submesh with indexType .uint32 and primitiveType .triangle. Meshes with uint16 indices, lines, points, or strips render wrong.

- `2026-10-11T21:42:01Z`: Checked: SwiftMesh's MetalMesh.Submesh has no index type or primitive type; it is documented as UInt32 triangles and every MetalMesh init produces that. So the renderer's .uint32/.triangle matches every mesh this scene graph can hold today, and there is no failing case to reproduce here. Punting: the fix starts in SwiftMesh (add indexType/primitiveType to MetalMesh.Submesh) or in a scene graph mesh type that is not MetalMesh (likely needed for glTF, #16). Unblocker: decide which, then the renderer change is small. Note the PBR path (#26) already passes primitiveType through PBRGeometryBuilder.
- `2026-10-11T21:48:27Z`: Filed upstream: SwiftMesh #108 (add indexType/primitiveType to MetalMesh.Submesh).

---

## 23: Renderer ignores camera node's transform

+++
status: closed
priority: medium
kind: bug
labels: effort:s, area:renderer
created: 2026-10-11T21:26:55Z
updated: 2026-10-11T21:43:02Z
closed: 2026-10-11T21:43:02Z
+++

BlinnPhongSceneGraphElement takes cameraMatrix as a parameter and only uses the first camera node's projection. The camera node's world transform is ignored, so cameras placed in the scene graph have no effect on the view. Other camera nodes are also ignored.

- `2026-10-11T21:31:55Z`: Also applies to the PBR renderer (#26): the camera node's world transform should drive the view matrix in every renderer.

---

## 24: Blinn-Phong lights use only position, not orientation

+++
status: closed
priority: medium
kind: bug
labels: area:renderer, effort:m
created: 2026-10-11T21:26:55Z
updated: 2026-10-12T15:38:55Z
closed: 2026-10-12T15:38:55Z
+++

The renderer builds Lighting from each light node's world translation only. Directional and spot lights need the node's orientation, which is dropped.

- `2026-10-11T21:31:55Z`: Also applies to the PBR renderer (#26): PBRLight needs a direction from the node's world rotation.
- `2026-10-11T21:43:31Z`: PBR path: fixed in #26 (pbrLight maps node -Z to PBRLight.direction); regression test pbrLightDirectionFollowsNodeRotation added. Blinn-Phong: punting. The AddOns Blinn-Phong shader (BlinnPhongShaders.metal) treats every light as a point light and Lighting only carries lightPositions, so there is nowhere to pass a direction from here. Unblocker: add light directions (and directional/spot handling) to Lighting + BlinnPhongShaders in MetalSprocketsAddOns, then pass the node's -Z axis from BlinnPhongMaterialRenderer.
- `2026-10-12T15:22:46Z`: Upstream: MetalSprocketsAddOns #91 (directional/spot lights in Blinn-Phong). Plan: implement there, push, then pass node directions from BlinnPhongMaterialRenderer.

---

## 25: BlinnPhongMaterial conformance uses @unchecked Sendable

+++
status: closed
priority: low
kind: task
labels: effort:s, area:renderer
created: 2026-10-11T21:26:55Z
updated: 2026-10-12T15:15:27Z
closed: 2026-10-12T15:15:27Z
+++

Material requires Sendable, so the renderer adds a retroactive @unchecked Sendable to BlinnPhongMaterial. This hides possible data races. Related to #10.

- `2026-10-12T15:15:27Z`: Fixed by dropping the Sendable requirement from Material. A checked retroactive conformance is not allowed (Sendable must be declared in the type's file), and MTLTexture/MTLSamplerState are not Sendable in the current SDK, so BlinnPhongMaterial can never be checked-Sendable. Node is a non-Sendable class anyway, so the requirement bought nothing. No regression test: this is a compile-time property.

---

## 26: Render a SceneGraph with MetalSprocketsPBR

+++
status: closed
priority: high
kind: feature
labels: effort:l, area:renderer
created: 2026-10-11T21:31:42Z
updated: 2026-10-11T21:41:44Z
closed: 2026-10-11T21:41:44Z
+++

Add a PBR renderer next to the Blinn-Phong one. Build a PBRModel and PBRPose from the scene graph's mesh nodes with PBR materials and draw with PBRScene, so scenes get PBR, IBL, transmission, culling and batching. Needs a PBR material type usable on nodes. See MetalSprocketsGLTF #121. Depends on #13 for mixed-material scenes.

---

## 27: Per-node visibility

+++
status: closed
priority: low
kind: feature
labels: effort:s, area:scenegraph
created: 2026-10-11T21:31:42Z
updated: 2026-10-12T15:16:17Z
closed: 2026-10-12T15:16:17Z
+++

Add a visibility flag on Node that hides the node and its subtree in every renderer. glTF KHR_node_visibility needs it.

---

## 28: Per-node and per-mesh bounds

+++
status: closed
priority: medium
kind: feature
labels: effort:m, area:scenegraph
created: 2026-10-11T21:31:43Z
updated: 2026-10-12T15:05:41Z
closed: 2026-10-12T15:05:41Z
+++

Nodes have no bounding boxes. Add local mesh bounds and cached world bounds per node. Needed for culling (#11), camera framing and picking. Should be renderer-independent.

---

## 29: Change tracking for cheap renderer updates

+++
status: closed
priority: medium
kind: enhancement
labels: effort:m, area:scenegraph
created: 2026-10-11T21:31:43Z
updated: 2026-10-12T15:04:39Z
closed: 2026-10-12T15:04:39Z
+++

Renderers rebuild everything each frame. Track what changed (transforms only vs structure, materials, meshes) so a renderer can update a pose without rebuilding its model. Matters most for the PBR path, where PBRModel is costly to build. Related to #14.

---

## 30: Skins and joints in the scene graph

+++
status: closed
priority: medium
kind: feature
labels: effort:l, area:animation
created: 2026-10-11T21:31:43Z
updated: 2026-10-12T15:11:01Z
closed: 2026-10-12T15:11:01Z
+++

Add format-neutral skin data: joint node references, inverse bind matrices, and per-vertex joints/weights on meshes. Renderers compute joint palettes from node world transforms. Scope to what glTF needs. Split from #15.

---

## 31: Load USD/USDZ into a SceneGraph

+++
status: open
priority: low
kind: feature
labels: effort:xl, area:assets
milestone: Assets-and-Materials
created: 2026-10-11T21:31:43Z
updated: 2026-11-23T02:14:51Z
+++

USD/USDZ files cannot be loaded into a SceneGraph with the same rendering and animation as glTF. The ModelIO importer (#37) reads some USD, but not skinning, blend shapes, material bindings or animation fully. Split from #16.

Decided: use USDKit (27 SDKs). It exposes core USD (stage, layers, prims, attributes, relationships, xform ops, time codes, variant sets) but no typed UsdGeom/UsdShade/UsdSkel/UsdLux wrappers, so schema attributes are read by name. It needs OS 27, so the importer goes in its own target and the core stays on 26.

---

## 32: Blinn-Phong renderer: instancing and opaque/transparent split

+++
status: closed
priority: low
kind: enhancement
labels: effort:m, area:renderer
created: 2026-10-12T15:06:44Z
updated: 2026-10-12T15:40:10Z
closed: 2026-10-12T15:40:10Z
+++

Split from #11 (culling and front-to-back sorting are done).

Remaining:
- Instancing: repeated mesh+material entries (e.g. the 15 crates in the physics demo) still draw one call each. The AddOns BlinnPhongShader takes one model matrix per draw, so instancing needs per-instance matrices in the shader (MetalSprocketsAddOns) first.
- Opaque vs transparent: BlinnPhongMaterial has no alpha or blend mode, so there is nothing to split on yet. Needs a material alpha first, then draw transparent entries back-to-front after opaque ones.

The PBR renderer already does both.

- `2026-10-12T15:22:46Z`: Upstream for instancing: MetalSprocketsAddOns #92.
- `2026-10-12T15:40:10Z`: Instancing done with BlinnPhongShader(instanced:) (AddOns #92). Transparency split moved to #36 (blocked on material alpha).

---

## 33: Animation layers, blending and state machine

+++
status: closed
priority: low
kind: feature
labels: effort:l, area:animation
created: 2026-10-12T15:08:08Z
updated: 2026-10-12T15:29:03Z
closed: 2026-10-12T15:29:03Z
+++

Split from #15. #15 added clips (TRS + weights channels, step/linear/cubic), AnimationClip.apply and a single-clip AnimationPlayer.

Not yet moved from MetalSprocketsGLTF: weighted layers and blending (GLTFAnimationLayer, additive deltas, rotation blending), root motion, and GLTFAnimationStateMachine. Also KHR_animation_pointer targets beyond nodes (materials, lights, cameras, visibility).

Do this when glTF loading (#16) needs it.

- `2026-10-12T15:29:03Z`: Done: AnimationLayer, AnimationMixer (override blending with rest fill, nlerp rotations, additive layers, root motion), AnimationController (cross-fades, phase-synced blend, additive tracks, root motion measurement) and AnimationStateMachine, ported from MetalSprocketsGLTF to scene graph nodes. Not done: KHR_animation_pointer targets beyond nodes (materials, lights, cameras, visibility); scene graph clips only target node TRS and morph weights.

---

## 34: Blinn-Phong renderer ignores morph targets and skins

+++
status: closed
priority: low
kind: enhancement
labels: effort:m, area:renderer
created: 2026-10-12T15:09:16Z
updated: 2026-10-12T15:26:52Z
closed: 2026-10-12T15:26:52Z
+++

Split from #21. Morph targets (Node.morphTargets + morphWeights) render in the PBR path only. The AddOns Blinn-Phong shader has no morph input, so Blinn-Phong meshes draw their base shape. Options: CPU-blend into a per-node vertex buffer when weights change, or add morph deltas to the AddOns shader. Also Node.meshBounds (#28) ignores morph offsets.

- `2026-10-12T15:11:01Z`: Also skins (#30): Blinn-Phong draws skinned meshes at their node transform in bind pose; Node.meshBounds ignores skinning.
- `2026-10-12T15:26:52Z`: Done for rendering: CPU morph + skin in core (MeshEntry.deformed), used by BlinnPhongMaterialRenderer. Not done: Node.meshBounds/subtreeBounds still ignore morph and skin deformation (deformed entries skip Blinn-Phong culling to stay correct). Tangents are not deformed.

---

## 35: DocC comments on public symbols

+++
status: closed
priority: low
kind: documentation
labels: effort:m, area:docs, release
created: 2026-10-12T15:17:53Z
updated: 2026-11-07T15:34:54Z
closed: 2026-11-07T15:34:54Z
+++

Split from #18, which got a README guide (scene building, rendering, custom renderers, reversed depth, change tracking, bounds, animation, limitations). Per-symbol DocC comments were left out on purpose: the API is changing quickly, and AGENTS.md asks for no doc comments unless asked. Do this once the API settles (after glTF loading, #16).

- `2026-11-07T15:34:54Z`: Fixed: every public declaration in all seven modules has a /// doc comment, except protocol witnesses (body, encode/init(from:), materialType, makeElement, isTransparent, appliesNodeOpacity, archive and manipulator methods), which inherit the documented protocol requirements. Done in steps: existing // comments above public declarations, enum cases and protocol requirements became doc comments; the rest were written by hand (the 21 NodeField components share one template). just check-docs (warnings as errors) passes; build 0 warnings; 327 tests pass; lint clean.

---

## 36: Blinn-Phong transparency: opaque/transparent split

+++
status: closed
priority: high
kind: enhancement
labels: effort:m, area:renderer
depends: 100
created: 2026-10-12T15:40:04Z
updated: 2026-10-15T13:18:16Z
closed: 2026-10-15T13:18:16Z
+++

Split from #32 (instancing done). BlinnPhongMaterial (MetalSprocketsAddOns) has no alpha or blend mode, so the renderer cannot tell transparent entries apart. Needs: alpha/blend mode on the material (upstream in MetalSprocketsAddOns, plus blending in BlinnPhongShader), then draw opaque first, transparent back-to-front with depth writes off. PBR already does this.

- `2026-10-14T13:31:44Z`: Related: #65 (renderingOrder demo needs transparency).
- `2026-10-14T13:36:18Z`: Looked at it. Punting: BlinnPhongMaterial and its shader live in MetalSprocketsAddOns, a remote dependency on main. The fragment shader always returns alpha 1, and the material has no opacity or blend mode, so transparency needs an upstream change. Options: (a) add opacity/blend mode to BlinnPhongMaterial and alpha output to BlinnPhongShader in MetalSprocketsAddOns (commit there; you push), then do the opaque-then-sorted-transparent split here; (b) give this repo its own Blinn-Phong shader in MetalSprocketsSceneGraphShaders with opacity, which duplicates AddOns code. Which do you want?
- `2026-10-14T13:54:48Z`: Decision: bring our own Blinn-Phong material and shaders into this repo (MetalSprocketsSceneGraphShaders + renderer target) and stop using BlinnPhongMaterial/BlinnPhongShader from MetalSprocketsAddOns. Then do the opaque/transparent split.
- `2026-10-15T02:31:16Z`: Related: #83, #96.
- `2026-10-15T12:02:24Z`: Depends on #100 (own Blinn-Phong).

---

## 37: Load ModelIO formats (OBJ, PLY, STL, ABC, USD) into a SceneGraph

+++
status: closed
priority: medium
kind: feature
labels: effort:m, area:assets
created: 2026-10-12T16:16:53Z
updated: 2026-10-13T20:40:29Z
closed: 2026-10-13T20:40:29Z
+++

Import any format MDLAsset reads into a SceneGraph, keeping the hierarchy (unlike SwiftMesh's [Mesh](mdlAsset:), which flattens).

Plan:
- Walk MDLAsset's MDLObject tree: one Node per object, local transform from MDLTransformComponent. Keyframed transforms (transform.localTransform(atTime:)) sampled into an AnimationClip.
- MDLMesh -> MTKMesh -> MetalMesh (SwiftMesh MetalMesh(mtkMesh:)), one submesh per MDLSubmesh with its own material.
- MDLMaterial -> PBRSceneMaterial (baseColor, metallic, roughness, emission, textures), Blinn-Phong fallback option.
- MDLLight / MDLCamera -> scene graph Light / Camera.
- Skinning/blend shapes only exist for USD sources in ModelIO; leave to the USDKit importer (#31).

Own target (e.g. MetalSprocketsSceneGraphModelIO), macOS/iOS 26, so users only pay for the formats they use. Related: #16 (glTF), #31 (USDKit).

- `2026-10-13T20:21:49Z`: Related: #31 (USD via ModelIO overlaps the dedicated USD loader).
- `2026-10-13T20:40:29Z`: Added MetalSprocketsSceneGraphModelIO (ModelIOSceneGraph). Hierarchy, local transforms, sampled keyframe animation, meshes (repacked to position/normal/texcoord, normals generated if missing), per-submesh PBR or Blinn-Phong materials (base color, metallic, roughness, emission; base color and emission textures), perspective cameras, lights. Not done: normal/metallic/roughness/occlusion textures, orthographic cameras; skins and blend shapes left to #31. Tests cover an OBJ with two materials and USDA hierarchy; cameras, lights, textures and animation are not unit tested.

---

## 38: Physics as part of the scene graph

+++
status: closed
priority: medium
kind: feature
labels: effort:l, area:physics
created: 2026-10-12T16:17:40Z
updated: 2026-10-15T20:07:19Z
closed: 2026-10-15T20:07:19Z
+++

Physics exists only in the demo app: PhysicsSimulation (Demo/.../PhysicsDemo.swift) steps a Jolt world and copies body positions/rotations onto node transforms each frame. No library target knows about physics, and SwiftJolt is linked by an absolute Scratch path.

Want a physics layer in its own target (e.g. MetalSprocketsSceneGraphPhysics):
- Per-node physics data: body type (static/dynamic/kinematic), shape (box, sphere, capsule, convex hull or mesh from MetalMesh/bounds #28), mass, friction, restitution.
- A world that creates bodies from the graph, steps, and writes results to node TRS (#20), bumping only the transform revision (#29).
- Kinematic nodes driven by animation (#15/#33) push into the simulation.
- Adding/removing nodes adds/removes bodies.

Prerequisite: SwiftJolt needs a proper dependency (git URL or relative path), not the absolute Scratch path. Then move the physics demo into DemoSupport.

- `2026-10-12T16:28:54Z`: SwiftJolt needs: #43 (set body position/rotation, move kinematic) for kinematic/reset support; #3/#5/#1/#6 for mesh/convex/capsule/compound colliders; #25 mass/damping; #27 contact events; #41 remote binary; #42 init. Also #44 (license) and #45 (example product) before depending on it.
- `2026-10-13T20:21:45Z`: Related: #53 (per-frame update hooks).
- `2026-10-14T13:44:42Z`: Checked prerequisites. Punting: blocked on SwiftJolt. It is still linked by an absolute Scratch path with no remote, and the APIs this needs are all open there: #43 (set position/rotation, kinematic moves), #25 (mass/damping), #27 (contacts), #1/#3/#5/#6 (capsule/mesh/convex/compound shapes), #42 (engine init), #44 (license). Unblocker: land SwiftJolt #43 and #25 and give it a git URL, or decide on a backend-neutral physics protocol in this repo first (body type, shape, mass and material on nodes, with a pluggable world), with Jolt as one implementation.
- `2026-10-14T13:54:48Z`: Decision: depend on SwiftJolt by local path for now; sort out paths later.
- `2026-10-15T20:07:19Z`: Added SceneGraph.PhysicsBody + Node.physicsBody (core, backend-neutral) and the MetalSprocketsSceneGraphPhysics target (SceneGraphPhysicsWorld on SwiftJolt by git URL): syncs bodies with the graph, kinematic push, writes dynamic poses (transform revision only). Physics demo ported. Docs not updated yet.

---

## 39: Hit testing: ray picking against the scene graph

+++
status: closed
priority: medium
kind: feature
labels: effort:m, area:scenegraph
created: 2026-10-13T20:20:22Z
updated: 2026-10-13T20:42:32Z
closed: 2026-10-13T20:42:32Z
+++

Can't find which node or submesh a screen point or a world ray hits. SceneKit has `hitTest(_:options:)` and `rayTestWithSegment`.

Want: a ray-to-scene query that returns the nodes and submeshes it hits, sorted by distance, with the world position, the normal and the triangle index. Also a helper that makes the ray for a screen point from the camera and viewport.

- `2026-10-13T20:21:45Z`: Related: #47 (hit-test category masks).

---

## 40: Node constraints (look-at, billboard, distance, IK)

+++
status: closed
priority: medium
kind: feature
labels: effort:m, area:scenegraph
created: 2026-10-13T20:20:22Z
updated: 2026-10-13T21:19:39Z
closed: 2026-10-13T21:19:39Z
+++

Nothing changes a node's transform automatically from other nodes. SceneKit has `SCNLookAtConstraint`, `SCNBillboardConstraint`, `SCNDistanceConstraint`, `SCNIKConstraint` and others.

Want: constraints on a node that run after animation and before rendering. Start with look-at and billboard.

- `2026-10-13T21:19:39Z`: Implemented look-at, billboard (all axes or Y only) and distance. IK not done; filed as a follow-up.

---

## 41: Actions: SCNAction-style procedural animation

+++
status: closed
priority: high
kind: feature
labels: area:animation, effort:m
created: 2026-10-13T20:20:23Z
updated: 2026-10-13T21:13:48Z
closed: 2026-10-13T21:13:48Z
+++

Only keyframe clips exist. SceneKit has `SCNAction` (move, rotate, scale, fade, wait, sequence, group, repeat, custom block, timing modes).

Want: actions that a node runs, advanced by the same clock as `AnimationPlayer`.

---

## 42: Implicit animation of node property changes

+++
status: closed
priority: medium
kind: feature
labels: area:animation, effort:m
created: 2026-10-13T20:20:23Z
updated: 2026-10-13T21:25:23Z
closed: 2026-10-13T21:25:23Z
+++

Changing a node property has an immediate effect. SceneKit animates property changes made in an `SCNTransaction` (duration, timing function, completion).

Want: a way to animate transform and morph weight changes over time without making a clip.

- `2026-10-13T21:25:23Z`: SceneGraph.Transaction.animate(duration:timingMode:_:completion:) animates transform and morphWeights changes via node actions. Known gap: if a later animation replaces a running one, the first one's completion is not called.

---

## 43: Scene environment: background, skybox and IBL

+++
status: closed
priority: medium
kind: feature
labels: area:renderer, effort:m
created: 2026-10-13T20:20:23Z
updated: 2026-10-13T20:44:45Z
closed: 2026-10-13T20:44:45Z
+++

The scene graph has no background or environment. The PBR environment is set on `PBRMaterialRenderer`, not on the scene. SceneKit has `scene.background` and `scene.lightingEnvironment`.

Want: a background (color, cube map or equirect) and an IBL environment that belong to the scene and are used by all renderers.

- `2026-10-13T20:21:45Z`: Related: #45 (HDR/tone mapping), #44 (fog).
- `2026-10-13T20:44:45Z`: Added SceneGraph.environment (background none/color/environment(blur:), map: any EnvironmentMap, intensity, rotation), SceneGraphBackgroundRenderer, PBREnvironment: EnvironmentMap. Color backgrounds set the pass clear color; PBR draws the environment background. Blinn-Phong ignores the IBL map. Not visually verified in the demo.

---

## 44: Fog

+++
status: closed
priority: medium
kind: feature
labels: area:renderer, effort:s
created: 2026-10-13T20:20:23Z
updated: 2026-10-14T13:43:34Z
closed: 2026-10-14T13:43:34Z
+++

No renderer supports fog. SceneKit has `fogStartDistance`, `fogEndDistance`, `fogColor` and `fogDensityExponent`.

Want: fog settings on the scene, used by Blinn-Phong and PBR.

- `2026-10-13T20:21:45Z`: Related: #43 (scene environment).

---

## 45: Camera post-processing: HDR, bloom, depth of field, tone mapping

+++
status: open
priority: low
kind: feature
labels: area:renderer, effort:l, umbrella
milestone: Rendering-2
created: 2026-10-13T20:20:23Z
updated: 2026-11-23T03:45:46Z
+++

Camera post-processing is incomplete compared with SceneKit cameras. Done: SceneGraph.postProcessing (SSAO, exposure, contrast, saturation, vignette, color grading), tone mapping in every renderer (#501) and automatic exposure (#508).

Missing:
- A real HDR path. Each renderer tone-maps into the 8-bit view, so later passes only see clipped color.
- Bloom, depth of field and motion blur (merged from #399). Motion blur also needs per-pixel velocity (#510).

Decided (2026-11-23): when bloom or depth of field is on, draw the scene linear into an rgba16Float target, then run bloom (bright pass and blur chain) and tone mapping as post passes into the view; renderers skip their own tone mapping in that path. The default path stays as today. Split into bloom, depth of field and motion blur subtasks when started. The SSAO blur is split out to its own issue.

Related: #43, #501, #508.

- `2026-11-23T03:45:46Z`: Split into #640 (HDR path and bloom, first), #641 (depth of field), #642 (motion blur).

---

## 46: Level of detail per node

+++
status: closed
priority: low
kind: feature
labels: area:renderer, effort:m
created: 2026-10-13T20:20:23Z
updated: 2026-10-15T03:14:09Z
closed: 2026-10-15T03:14:09Z
+++

A node always draws the same mesh. SceneKit has `SCNLevelOfDetail` (other geometry by screen-space radius or distance).

Want: LOD meshes on a mesh node; `meshEntries()` (or the renderer) picks one by camera distance or screen size.

---

## 47: Category bitmasks and rendering order

+++
status: closed
priority: medium
kind: feature
labels: effort:m, area:scenegraph
created: 2026-10-13T20:20:23Z
updated: 2026-10-13T21:27:33Z
closed: 2026-10-13T21:27:33Z
+++

Lights affect all nodes, cameras see all nodes, and there is no way to set draw order. SceneKit has `categoryBitMask` (with light `categoryBitMask`, camera and hit-test masks) and `renderingOrder`.

Want: a category bitmask on nodes, and filter masks on lights, cameras and queries. Also a rendering order value for transparent or overlay content.

- `2026-10-13T20:21:45Z`: Related: #39 (hit-test masks).
- `2026-10-13T21:27:33Z`: Added Node.categoryBitMask (default 1), Camera.categoryBitMask, Node.lightCategoryBitMask (for light nodes), hitTest(_:categoryBitMask:), Node.renderingOrder. SceneGraphElement batches entries by order and affecting lights. Also fixed PBRMaterialRenderer's model cache, which keyed only on revision and would return the wrong model for a second entry set in one frame. Rendering order does not turn off depth testing.

---

## 48: Custom shaders per material without a new renderer

+++
status: closed
priority: medium
kind: feature
labels: area:renderer, effort:l
created: 2026-10-13T20:20:23Z
updated: 2026-10-14T13:51:10Z
closed: 2026-10-14T13:51:10Z
+++

To use a custom shader you must write a whole `SceneGraphMaterialRenderer`. SceneKit has shader modifiers and `SCNProgram` on a single material.

Want: an easier way to change shading for one material, for example shader modifier hooks in Blinn-Phong or PBR, or a generic renderer that takes a shader.

- `2026-10-14T13:51:10Z`: Added ShaderMaterial + ShaderMaterialRenderer (SCNProgram-style). Shader modifiers (snippet injection into Blinn-Phong/PBR) not done; they need upstream shader changes.

---

## 49: Built-in shape and text node helpers

+++
status: closed
priority: high
kind: enhancement
labels: effort:s, area:scenegraph
created: 2026-10-13T20:20:23Z
updated: 2026-10-13T21:11:43Z
closed: 2026-10-13T21:11:43Z
+++

SceneKit has `SCNBox`, `SCNSphere`, `SCNText` and others as node geometry with editable parameters. Here you must build a `MetalMesh` from a SwiftMesh shape yourself.

Want: helpers that make mesh nodes for common shapes and text. Check what SwiftMesh already gives first (it has shape generators and `TextExtrusion`).

---

## 50: Particle systems

+++
status: closed
priority: low
kind: feature
labels: area:renderer, effort:l
created: 2026-10-13T20:20:23Z
updated: 2026-10-15T03:28:26Z
closed: 2026-10-15T03:28:26Z
+++

No particles. SceneKit has `SCNParticleSystem` attached to nodes.

Want: a particle emitter as node content, with a GPU simulation and a renderer for it.

---

## 51: Positional audio

+++
status: closed
priority: low
kind: feature
labels: area:audio, effort:m
created: 2026-10-13T20:20:23Z
updated: 2026-10-15T03:22:06Z
closed: 2026-10-15T03:22:06Z
+++

No audio. SceneKit has `SCNAudioSource`, `SCNAudioPlayer` and `audioListener`.

Want: audio sources on nodes, positioned in 3D from the world transform, and a listener node (default: the camera). Probably with AVAudioEngine.

---

## 52: Save and load a scene graph

+++
status: closed
priority: medium
kind: feature
labels: area:assets, effort:l
created: 2026-10-13T20:20:23Z
updated: 2026-11-04T20:52:33Z
closed: 2026-11-04T20:52:33Z
+++

A scene graph can't be saved. SceneKit can archive `SCNScene` (`.scn`) and export it.

Want: a file format for the node tree, transforms, content, materials, animation, skins and morph targets. Mesh data could be stored inline or as external references. Different from glTF and USD import (#16, #31).

- `2026-10-13T20:21:45Z`: Related: #16, #31, #37 (importers).
- `2026-10-13T20:45:21Z`: Looked at the model. Punting: this needs design decisions that the code cannot answer. (1) Materials are 'any Material' and projections 'any ProjectionProtocol' (open protocols), so decoding needs a type registry or a closed set of types. (2) Textures (MTLTexture inside PBRMaterial/BlinnPhongMaterial) and PBREnvironment maps have no source data to write back. (3) Container format: one JSON file with base64 mesh data, a package directory (scene.json + .bin buffers + images), or glTF export instead of a new format. Proposal: a package directory: scene.json (Codable nodes, TRS, skins by node id, morphs, clips, environment settings), one .bin per MetalMesh (vertex/index buffers + descriptor), PNG/EXR for textures read back from the GPU, and a MaterialCodec registry that renderer modules register (PBR, Blinn-Phong). Unblocker: OK this design (or prefer glTF export), and say if reading textures back from the GPU is acceptable.
- `2026-10-13T20:50:31Z`: Deferred: scene graphs are built by hand (or imported) for now.
- `2026-10-22T15:28:24Z`: Design decided: a package directory (.scenesprocketsd) with scene.json for the graph; glTF content by reference (the original file copied into the package); generated meshes written as glTF too (needs SwiftGLTF builder APIs). Core first: node tree, transforms, flags, shapes, materials, lights, cameras, environment/fog/post. Animations, skins, morphs, constraints, physics, particles later. Split into the issues below.
- `2026-10-25T01:34:52Z`: #157 (glTF kept by reference) and #158 (generated meshes as glTF) are done.
- `2026-11-04T20:52:33Z`: All split-out subtasks are closed (#156-#165, #180): SceneArchive writes and reads .scenesprocketsd packages, and the Composer saves and opens them. Remaining gaps are tracked separately: #179 (animation clips, running actions) and #182 (audio players, LOD). Closing this umbrella.

---

## 53: Per-frame update hooks and a scene view wrapper

+++
status: closed
priority: low
kind: enhancement
labels: area:renderer, effort:m
created: 2026-10-13T20:20:23Z
updated: 2026-10-13T21:18:24Z
closed: 2026-10-13T21:18:24Z
+++

There is only `RenderView` plus `SceneGraphElement`. SceneKit has `SCNView` and an `SCNSceneRendererDelegate` with update, apply-animations, simulate-physics and will-render callbacks.

Want: a ready-made SwiftUI view that has a camera, a frame clock and update hooks, so apps don't have to build the loop themselves.

- `2026-10-13T20:21:45Z`: Related: #38 (physics step hook).
- `2026-10-13T21:05:11Z`: Related: #56 (SceneView). #56 likely covers this issue.
- `2026-10-13T21:18:24Z`: Covered by #56 (SceneView + SceneViewDelegate).

---

## 54: glTF scene graph loader: pointer animations

+++
status: closed
priority: low
kind: enhancement
labels: area:assets, effort:m
created: 2026-10-13T20:37:21Z
updated: 2026-10-15T23:35:09Z
closed: 2026-10-15T23:35:09Z
+++

MetalSprocketsSceneGraphGLTF (#16) does not map these glTF features into the scene graph:

- EXT_mesh_gpu_instancing copies.
- KHR_node_visibility. The `isVisible` property is internal in MetalSprocketsGLTF.
- Orthographic cameras. The scene graph has no orthographic projection.
- KHR_animation_pointer channels for materials, lights, cameras and visibility.

The loader adds a warning for skipped cameras and channels.

- `2026-10-15T02:31:16Z`: Related: #87.
- `2026-10-15T02:59:59Z`: Done: EXT_mesh_gpu_instancing copies become child nodes (skinned meshes keep one), KHR_node_visibility sets isVisible. Left: orthographic cameras (needs #87) and KHR_animation_pointer channels (needs key-path animation targets, #89).
- `2026-10-15T19:48:51Z`: Orthographic cameras now load (done in #87); only KHR_animation_pointer remains.
- `2026-10-15T21:32:48Z`: Done: KHR_animation_pointer channels for KHR_node_visibility, lights (color, intensity, range, spot cone angles) and cameras (yfov, ymag, znear, zfar) become property channels; new Property statics visibility, lightRange, lightInner/OuterConeAngle, cameraVerticalFieldOfView, cameraHalfHeight, cameraNear/Far. Left: material channels. MetalSprocketsGLTF parses /materials/N/... into GLTFAnimationPointer.MaterialProperty and PBRMaterial.AnimatedState, both internal. Unblocker: OK to make those public in MetalSprocketsGLTF (and push), or should the scene graph map material pointers itself? Camera xmag/aspectRatio are skipped on purpose (width follows the view).
- `2026-10-15T21:58:17Z`: No API consumers: public API can change freely. Making MetalSprocketsGLTF material pointer types public is fine (MetalSprocketsGLTF#175).

---

## 55: ModelIO loader: normal, metallic, roughness and occlusion textures

+++
status: closed
priority: low
kind: enhancement
labels: area:assets, effort:s
created: 2026-10-13T20:40:29Z
updated: 2026-10-15T02:55:06Z
closed: 2026-10-15T02:55:06Z
+++

MetalSprocketsSceneGraphModelIO (#37) reads only base color and emission textures. Model I/O keeps normal, metallic, roughness and ambient occlusion maps as separate textures. The PBR material expects the glTF layout: one metallic-roughness texture (roughness in green, metallic in blue) and a tangent attribute for normal maps.

Want: pack the metallic and roughness maps into one texture, add tangents when a normal map exists, and bind the normal and occlusion textures.

---

## 56: SceneView: SwiftUI view modeled on SceneKit's SceneView

+++
status: closed
priority: high
kind: feature
labels: area:renderer, effort:l
created: 2026-10-13T21:05:11Z
updated: 2026-10-13T21:18:24Z
closed: 2026-10-13T21:18:24Z
+++

Showing a scene graph today means building it by hand from `RenderView`, `SceneGraphElement`, `.interactiveCamera`, a frame clock, a tap-to-pick handler and size tracking, as `DemoView` in the demo app does. SceneKit has `SceneView(scene:pointOfView:options:delegate:)`.

Want: a `SceneView` that looks and feels like SceneKit's:

- `SceneView(sceneGraph:pointOfView:options:renderers:)`. Default renderers: Blinn-Phong and PBR.
- Options like SceneKit's: `.allowsCameraControl`, `.autoenablesDefaultLighting`, `.rendersContinuously`, `.jitteringEnabled` (if it applies), `.temporalAntialiasingEnabled` (if it applies).
- Per-frame update hooks (see #53).
- Optional hit-test helper for taps, using `SceneGraph.hitTest`.
- `pointOfView` binding to a camera node; with camera control the user camera moves that node or an internal free camera, as in SceneKit.

Then replace the demo app's `DemoView` plumbing with it.

Related: #53 (update hooks and view wrapper; may be closed by this issue).

- `2026-10-13T21:18:24Z`: Not verified in the running app (camera control, picking, pause); tests and Demo build pass. Not implemented: rendersContinuously, jittering and temporal antialiasing options.

---

## 57: Inverse kinematics constraint

+++
status: closed
priority: low
kind: feature
labels: area:scenegraph, effort:m
created: 2026-10-13T21:19:39Z
updated: 2026-10-15T03:15:38Z
closed: 2026-10-15T03:15:38Z
+++

Constraints (#40) cover look-at, billboard and distance. SceneKit also has SCNIKConstraint: a chain of joint nodes is turned so that its end reaches a target, with angle limits per joint.

Want: `.inverseKinematics(chainRoot:target:)`, using CCD or FABRIK, with optional joint angle limits.

- `2026-10-15T02:31:16Z`: Related: #91.

---

## 58: Honor receivesShadow and add point/spot light shadows

+++
status: closed
priority: medium
kind: enhancement
labels: area:renderer, effort:m
created: 2026-10-13T21:24:15Z
updated: 2026-10-14T13:39:33Z
closed: 2026-10-14T13:39:33Z
+++

Shadows (#12) use a shadow map per directional light and a screen-space mask pass. Because the mask darkens every pixel behind a caster, `receivesShadow: false` has no effect. Point and spot lights cast no shadows.

Want:
- Exclude non-receivers from the mask, for example with a stencil bit or a receiver mask texture written in the scene pass.
- Perspective shadow maps for spot lights and cube shadow maps for point lights.

- `2026-10-14T13:31:44Z`: Related: #59, #60 (other shadow issues).
- `2026-10-14T13:39:33Z`: Spot (1 perspective slice) and point (6 x 90 degree slices) shadows done, within AddOns ShadowMap's 8 slices. receivesShadow not done: needs a receiver mask in AddOns ShadowMaskPass; split into a new issue.

---

## 59: Shadow flicker on still frames (self-shadowed fox, Dice tray and dice)

+++
status: closed
priority: medium
kind: bug
labels: area:renderer, effort:m
milestone: Correctness
created: 2026-10-14T01:11:25Z
updated: 2026-11-20T06:32:00Z
closed: 2026-11-16T21:24:14Z
+++

In the Imported Assets demo, shadowed pixels sometimes flash unshadowed for a frame. It is mostly the fox's self-shadowed side. It happens with the camera still and the animation paused (speed 0). The flashes are random and rare. They are clearly less frequent with the inspector sidebar closed, so they likely depend on frame timing.

Context: SceneGraphShadows draws a shadow map per directional light (ShadowCasterDepthPass), then the AddOns ShadowMaskPass darkens the drawable in screen space using the view's depth texture. Up to 3 frames are in flight, and they share one depth texture.

Fixed already: a whole-shadow blink while rotating the camera. The scene pass now starts with QueueBarrier(after: .dispatch, before: [.vertex, .fragment]).

Tried, no effect:
- `.barrierAfterPass(after: .dispatch, beforeQueueStages: [.vertex, .fragment])` on the mask pass.
- 6 shadow map slots instead of 3.

Verified with per-frame logging: every frame drew shadows, and the depth and mask passes used the same shadow map slot. Presentation (signalDrawable) comes after the whole command buffer.

Next steps: capture a GPU trace of a flashing frame, or render into renderer-owned depth textures, one per frame in flight, so frames share nothing.

\- `2026-10-14T01:14:55Z`: Possibly caused by shadow acne (#60): borderline texels flip between lit and shadowed. Check again after fixing #60.
\- `2026-10-21T21:02:38Z`: Also seen in the Dice demo (Demos > Dice), on what should be a completely still frame: after the dice land and settle, the shadows of the tray walls and of the dice flicker. Nothing is moving then: Jolt puts the settled dice to sleep, so their transforms stop changing (logged: a settled die keeps the same world position frame after frame), and sceneGraph.bounds stays at the tray ((-3.2, -0.2, -2.2) to (3.2, 0.6, 2.2)), so the directional shadow view (fitted to bounds in shadowViewsAndDroppedLights) does not move either. That rules out shadow-frustum shimmer from changing bounds.

Setup: one directional light (Sun, eye [2.5, 7, 3] looking at the origin, intensity 2.5) plus a point fill light; SceneGraphShadows(intensity: 0.65, softness: 2); Blinn-Phong tray (pine texture), PBR dice.

Not reproducible offscreen: DemoSnapshot renders one frame at a time and waits for the GPU, and those frames are stable. That fits the frame-timing theory above (frames in flight sharing the view depth texture). #60 acne is also visible on the tray floor at this angle, but acne should not flicker on a still frame unless the inputs change.

- `2026-11-07T15:50:34Z`: Autonomous run: investigated, no fix. Findings: (1) The Dice sighting (2026-10-21) is after Blinn-Phong (#71, 10-15) and PBR (#102, 10-16) started sampling shadows in their shaders, and the dice scene is Blinn-Phong plus PBR, so the flicker is not only in the screen-space ShadowMaskPass that the original theory centers on. (2) Shadow map slots are picked by submission index and the caster pass ends with barrierAfterPass(after: .fragment, ...); 6 slots made no difference, so slot reuse looks ruled out. Remaining suspects on the in-shader path: per-frame data the shaders read (light view-projection matrices, shadow slices) living in a buffer that the CPU rewrites while an earlier frame is still in flight. Punting: it only reproduces live, by timing, and I cannot verify a guess offscreen. Unblocker: a GPU trace of a flashing frame in the settled Dice demo, or permission to add per-frame logging of the shadow uniforms' buffer identity and contents and run the app to compare.
- `2026-11-07T16:59:58Z`: Question 1: Can you capture a GPU trace of a flashing frame in the settled Dice demo, or should I add per-frame logging of the shadow uniforms and compare?

---

## 60: Shadow acne on lit surfaces (depth bias ineffective)

+++
status: closed
priority: medium
kind: bug
labels: area:renderer, effort:s
created: 2026-10-14T01:14:55Z
updated: 2026-10-24T14:28:15Z
closed: 2026-10-24T14:28:15Z
+++

Surfaces that face the light show a fine dotted shadow pattern, and shadow edges are stepped. It is clearly visible on the fox's head in the Imported Assets demo. It may also cause the random flicker in #59, because borderline texels flip between lit and shadowed.

Cause: the hardware depth bias does almost nothing with the depth32Float shadow map. The constant bias is measured in float ULPs, so depthBias = 2 is close to zero. Only the slope part helps, and only on steep faces. The shadow map also covers the whole scene bounds (about 6 units) at 2048², so the fox gets few texels.

Fix: apply a world-space depth offset in the ShadowCasters vertex shaders. Push caster depth away from the light by about 1 to 2 texels, computed as orthoSize * 2 / resolution and converted to clip z through the orthographic range. Make it a property of SceneGraphShadows. Optionally fit the shadow map tighter (casters plus receivers in view), or raise the resolution.

Related: #59.

- `2026-10-16T02:38:45Z`: Tried to reproduce in a unit test: a flat plane lit by a directional or spot light, at about 7° and 20° grazing angles, with a distant object to stretch the shadow map. Covered both shadow paths: Blinn-Phong in-shader sampling and the screen-space mask (ShaderMaterial). Result: 0 self-shadowed pixels at 128x128 in every case. A box floor showed dark pixels, but those were side faces facing away from the light, so they were real shadows. Punting: I can't confirm that the depth-bias explanation is the cause. Unblocker: a screenshot or repro steps in the Imported Assets demo (window size, light setup), or permission to change the bias without a failing test.

---

## 61: Demo: shape nodes

+++
status: closed
priority: low
kind: task
labels: area:demo, effort:s
created: 2026-10-14T01:31:47Z
updated: 2026-10-14T13:30:12Z
closed: 2026-10-14T13:30:12Z
+++

Shapes (#49) have no demo. Add one that shows every SceneGraph.Shape (box, sphere, plane, cylinder, cone, capsule, torus, extruded text). Include sliders that change one shape's parameters live through `node.shape`.

---

## 62: Demo: node actions

+++
status: closed
priority: low
kind: task
labels: area:demo, effort:s
created: 2026-10-14T01:31:47Z
updated: 2026-10-14T13:30:12Z
closed: 2026-10-14T13:30:12Z
+++

Actions (#41) have no demo. The demo app advances actions every frame, but no demo runs any. Add one that runs move, rotate and scale actions with sequence, group, repeatForever and timing modes, and has a toolbar action that starts a one-shot sequence.

---

## 63: Demo: constraints

+++
status: closed
priority: low
kind: task
labels: area:demo, effort:s
created: 2026-10-14T01:31:47Z
updated: 2026-10-14T13:30:12Z
closed: 2026-10-14T13:30:12Z
+++

Constraints (#40) have no demo. Add one with a camera or spotlight that follows a moving node (`.lookAt`), billboarded quads that face the camera (`.billboard()` and `.billboard(freeAxes: .y)`), and a node held between distances from a target (`.distance`).

---

## 64: Demo: implicit animation (Transaction)

+++
status: closed
priority: low
kind: task
labels: area:demo, effort:s
created: 2026-10-14T01:31:47Z
updated: 2026-10-14T13:30:12Z
closed: 2026-10-14T13:30:12Z
+++

Implicit animation (#42) has no demo. Add one where clicking a node, or pressing a toolbar button, moves, rotates or scales it inside `SceneGraph.Transaction.animate`. Show the timing modes and `withoutAnimation`.

---

## 65: Demo: category masks and rendering order

+++
status: closed
priority: medium
kind: task
labels: area:demo, effort:s
created: 2026-10-14T01:31:47Z
updated: 2026-10-14T13:53:06Z
closed: 2026-10-14T13:53:06Z
+++

Category masks and rendering order (#47) have no demo. Add one where a light lights only some nodes (`lightCategoryBitMask`), a toggle hides a category from the camera (`Camera.categoryBitMask`), picking is limited to one category (`hitTest(_:categoryBitMask:)`), and `renderingOrder` matters, for example for transparent objects.

- `2026-10-14T13:30:12Z`: SceneKit Features demo covers lightCategoryBitMask and Camera.categoryBitMask. Still missing: hitTest(_:categoryBitMask:) in picking, and a visible renderingOrder example.
- `2026-10-14T13:31:44Z`: Related: #36 (Blinn-Phong transparency; a renderingOrder demo needs blended content).
- `2026-10-14T13:53:06Z`: SceneKit Features demo now has: picking limited to category 1 (SceneView hitTestCategoryBitMask, plus SceneView taps honor the camera mask), and two translucent ShaderMaterial panes whose renderingOrder swaps. Added ShaderMaterial.isTransparent (alpha blend, no depth write) to make order visible.

---

## 66: Honor receivesShadow in the shadow mask

+++
status: closed
priority: medium
kind: enhancement
labels: area:renderer, effort:m
created: 2026-10-14T13:39:33Z
updated: 2026-10-15T02:49:25Z
closed: 2026-10-15T02:49:25Z
+++

Split from #58. The screen-space ShadowMaskPass (MetalSprocketsAddOns) darkens every pixel behind a caster, so `receivesShadow: false` has no effect.

Want: the scene pass marks the pixels of receivers, for example with a stencil bit or a small receiver mask texture, and the mask pass skips the other pixels. This needs ShadowMaskPass to accept the mask (an upstream change in MetalSprocketsAddOns) or a mask kernel in MetalSprocketsSceneGraphShaders.

- `2026-10-14T13:55:09Z`: Related: #36 (own Blinn-Phong shaders could write a receiver mask), #58.

---

## 67: Demo: shadow controls (on/off, per light type)

+++
status: closed
priority: low
kind: task
labels: area:demo, effort:s
created: 2026-10-14T15:18:06Z
updated: 2026-10-15T03:20:48Z
closed: 2026-10-15T03:20:48Z
+++

Spot and point light shadows (#58) appear in SceneKit Features only because its lights happen to cast. No control turns shadows off, and no demo compares directional, spot and point shadows on their own.

Want: a shadows toggle and a light-type picker (directional / spot / point) in a demo, so each kind of shadow can be seen alone.

- `2026-10-14T15:42:08Z`: Related: #71 (shadow light-type controls would help isolate it).

---

## 68: Report when lights exceed the 8 shadow map slices

+++
status: closed
priority: low
kind: enhancement
labels: area:renderer, effort:xs
created: 2026-10-14T15:18:06Z
updated: 2026-10-15T02:52:57Z
closed: 2026-10-15T02:52:57Z
+++

SceneGraphShadows has 8 shadow map slices: a directional or spot light uses 1, a point light 6. Shadow views past 8 are dropped without any notice. SceneKit Features already uses all 8 (sun + spotlight + red point light), so adding a light there silently removes its shadows.

Want: a way to see this, for example a `droppedLightCount` on SceneGraphShadows or a one-time log message, and a note in the README.

- `2026-10-14T15:42:08Z`: Related: #71 (SceneKit Features uses all 8 slices).

---

## 69: PBR skinned tube collapses in the Morphs & Skinning demo

+++
status: closed
priority: medium
kind: bug
labels: area:renderer, effort:m
created: 2026-10-14T15:24:41Z
updated: 2026-10-14T17:25:19Z
closed: 2026-10-14T17:25:19Z
+++

In the Morphs & Skinning demo (formerly the Skinning demo), the tube bent by a three-joint skeleton renders correctly with Blinn-Phong (CPU skinning). The PBR copy (GPU skinning through PBRMaterialRenderer) collapses into a lump on the floor near its skeleton. Hiding everything else does not change it, so this is not caused by the demo merge. The old Skinning demo used identical code, so it was probably already broken. The skinned glTF fox (PBR) renders correctly.

Differences from the fox:
- The skin vertices come from SceneGraph.SkinVertex with ushort4 joints. The fox reads float4 joints back from the PBR mesh.
- The inverse bind matrices are computed from the joints' world transforms at setup. The skeleton node is offset in x; the tube node is at the origin.

Suspects: pbrPrimitiveInput (joint/weight attributes added after the dependency update), PBRNodeLayout joint indexing, or the joint matrix/pose path for skins whose mesh node is not under the skeleton. Repro: render DeformationDemo offscreen and hide everything except "PBR Tube".

- `2026-10-14T15:42:08Z`: Related: #70 (same demo).
- `2026-10-14T17:25:19Z`: Not a renderer bug: the demo's inverse bind matrices came from the joints' world transforms while the tube is modelled at the origin, so both renderers swung it around joints 1.5 away (CPU and GPU math agree). Fixed by computing them relative to the skeleton. Regression test: deformationDemoTubesFollowTheirSkeletons.

---

## 70: Morphs & Skinning demo: morphed blobs look wrong

+++
status: closed
priority: low
kind: bug
labels: area:demo, effort:s
created: 2026-10-14T15:36:23Z
updated: 2026-10-14T17:25:19Z
closed: 2026-10-14T17:25:19Z
+++

The blend-shape blobs in the Morphs & Skinning demo (formerly Morph Targets) look odd. In an offscreen render the "Spiky" target gives a fuzzy, noisy shell instead of clean spikes, on both the Blinn-Phong (CPU morph) and PBR (GPU morph) blobs.

The spiky target displaces each vertex along its normal by max(0, sin(18x) sin(18y) sin(18z)) * 0.45. On an icosphere with 4 subdivisions that frequency is probably too high for the mesh, so neighbouring vertices jump by very different amounts. Normals are not morphed for it either, so the lighting stays that of the sphere.

Want: a cleaner shape, for example fewer and broader spikes or a twist/bulge target, with normal deltas so the lighting follows the shape. Check whether the CPU and GPU blobs match.

- `2026-10-14T15:42:08Z`: Related: #69 (same demo).
- `2026-10-14T17:25:19Z`: Cause: the icosphere has separate vertices per face with face normals; displacing along normals tore faces apart. Now bumps follow the direction from the center, with normal deltas from welded smooth normals. Regression test: deformationDemoMorphKeepsSurfaceClosed.

---

## 71: Shadows badly broken in demos since the demo consolidation

+++
status: closed
priority: high
kind: bug
labels: area:renderer, effort:m
depends: 100
created: 2026-10-14T15:36:23Z
updated: 2026-10-15T12:36:55Z
closed: 2026-10-15T12:36:55Z
+++

Reported: shadows have been badly broken in the demos since the demo consolidation. Exact symptoms not yet recorded (wrong place, missing, all dark, flickering?) and which demos (SceneKit Features, Imported Assets).

Changes in that period that could cause it:
- #58 added spot (1 slice) and point (6 slices) light shadows. SceneKit Features now uses all 8 slices (sun + spotlight + red point light); before, only the sun cast. Perspective shadow views, their near/far fit, and how the AddOns mask combines slices (shadow factors are multiplied) are untested beyond a single box-over-floor scene.
- #65 added translucent panes (castsShadow false) and transparent ShaderMaterials. #48 added ShaderMaterial drawing.
- #44 fog pass runs after the shadow mask.

Next: get a screenshot or description, then render SceneKit Features offscreen with the sun only, the spot only, and the point only to find which light type is wrong.

- `2026-10-14T15:42:08Z`: needs-info: what the broken shadows look like (wrong place, missing, all dark, flicker?) and in which demos. Related: #67, #68.
- `2026-10-14T15:48:46Z`: Symptoms (SceneKit Features, screenshot 2026-10-14 11.46.47): (1) acne/z-fighting-like shadow pattern on the extruded text (see #60); (2) a giant dark, flickering wedge over the front of the floor, shaped like a light frustum. Probably a spot or point-light shadow view from #58 treating a large area as shadowed. Also only ~31 FPS with all 8 shadow views. Workaround: shadows toggle in the demo, default off.
- `2026-10-15T02:44:10Z`: Investigated offscreen (DemoSnapshot with Shadows on, each light alone, diffed against shadows off). Cause: the screen-space shadow mask multiplies every light's shadow factor and darkens the pixel, whatever light actually lights it. So (1) surfaces facing away from the red point light or the spotlight are 'self-shadowed' in those lights' maps and get darkened even where the sun lights them (all shapes go dark), (2) the red light only lights category 2 but its shadows darken everything, giving the large wedge-shaped dark areas on the floor. The geometry of each light's shadow alone looks right. Punting: a real fix needs per-light shadow factors inside the lighting shaders (MetalSprocketsAddOns Blinn-Phong and MetalSprocketsPBR), or a design call such as SceneKit-style per-light castsShadow (SceneKit defaults it to false) so only chosen lights cast. Which do you want?
- `2026-10-15T02:49:40Z`: Update after #66: the shadow mask kernel now lives in MSSG (SceneShadowMask). A fix without other libraries is possible: per pixel, weight each light's shadow by that light's contribution (N·L from depth-reconstructed normals, range/cone falloff, color*intensity) so a light that does not light a surface cannot darken it; and write each mesh's categoryBitMask into the mask pass so lightCategoryBitMask is respected. Say if you want that instead of per-light castsShadow.
- `2026-10-15T12:02:24Z`: Depends on #100 (own Blinn-Phong).
- `2026-10-15T12:36:55Z`: Fixed for Blinn-Phong (in-repo shader after #100): each light's shadow slices are sampled while shading and scale only that light's diffuse and specular; ambient is not shadowed; light category masks pick the lights per batch, so a light that does not reach a mesh cannot shadow it. The screen-space mask now skips Blinn-Phong pixels and is not run at all when every mesh is Blinn-Phong. PBR is still on the screen-space path: #102.

---

## 72: Use DemoKit for the demo app

+++
status: closed
priority: low
kind: task
labels: area:demo, effort:m
created: 2026-10-14T15:38:43Z
updated: 2026-10-14T17:08:24Z
closed: 2026-10-14T17:08:24Z
+++

The demo app has its own catalog and sidebar: DemoCatalog, Demo, DemoScene, ContentView. DemoKit (https://github.com/schwa/DemoKit, a SwiftUI library for putting demo views in one app with a searchable sidebar) already does this and is used by MetalSprocketsExamples.

Want: make each demo a DemoKit `DemoView` with `metadata`, replace the custom catalog and sidebar with DemoKit, and keep the per-demo inspector, toolbar actions and SceneView. Drop code that DemoKit makes redundant.

Related: the demos-in-own-target issue (so demos can also run from the CLI).

---

## 73: Put demos in their own SPM target, runnable from the CLI

+++
status: closed
priority: low
kind: task
labels: area:demo, effort:m
created: 2026-10-14T15:38:44Z
updated: 2026-10-14T17:08:24Z
closed: 2026-10-14T17:08:24Z
+++

Demos live in MetalSprocketsSceneGraphDemoSupport plus the Xcode demo app. The physics demo is in the app because it needs JoltPhysics. Running a demo needs Xcode and the app project.

Want: a demos target with all demos (physics too, once SwiftJolt is a package dependency, #38), plus an executable product so a demo can run from the CLI, for example `xcb run <demo-runner> -- <demo-id>`, opening a window or rendering frames offscreen to PNG. The Xcode app becomes a thin shell over the same target.

Related: Use DemoKit for the demo app.

---

## 74: Demo content and inspector extend under the toolbar with DemoKit

+++
status: closed
priority: medium
kind: bug
labels: area:demo, effort:s
created: 2026-10-14T16:40:19Z
updated: 2026-10-16T02:35:08Z
closed: 2026-10-16T02:35:08Z
+++

Since moving the demos to DemoKit (#72), the top of the demo view sits under the window toolbar. The FPS overlay (topTrailing, padded) is partly hidden, and the configuration inspector's Form starts under the toolbar (the first rows are cut off). Screenshots: 2026-10-14 12.16.32 and 12.21.40.

What is known:
- DemoKit's own description overlay on the same content is placed correctly, so its container respects the safe area.
- MetalSprocketsExamples uses the same pattern (RenderView, .interactiveCamera, a topTrailing frame-timing overlay, .demoConfiguration { Form }) and, as far as known, looks fine.
- Switching from our own .inspector to .demoConfiguration did not fix it.

The difference must be in SceneDemoView or SceneView: .onGeometryChange, .onTapGesture, the CameraControl modifier, the demo .toolbar items, or the metal view settings that change with shadows. Next: run the app and bisect those modifiers.

- `2026-10-14T16:47:38Z`: View hierarchy (MetalSprocketsSceneGraphDemo[49042].viewhierarchy): every split item, including the detail and the inspector hosting views, is full window height (1031 pt), which is normal on macOS 26. The visible rect starts 52 pt down (under the toolbar). The MTKView platform host frame is also 1031 pt tall from y=0, so SwiftUI lays out our detail content (and the inspector Form) with no top safe-area inset. Nothing in MetalSprocketsUI, Interaction3D or SceneView calls ignoresSafeArea. DemoKit's description overlay (a ScrollView) is inset correctly. Hypothesis, not verified: DemoKit's detail wrapper (ZStack { Color.clear; content }.clipped(), with .inspector applied inside it) loses the safe area for non-scroll content; the old ContentView put the demo directly in the split view's detail and was fine. Check: does MetalSprocketsExamples show its frame-timing overlay under the toolbar too?
- `2026-10-14T17:07:28Z`: Also happens in MetalSprockets-Examples, so it's in DemoKit. Filed DemoKit #22 (content underlaps toolbar) and added findings to DemoKit #21 (inspector). Blocked on those.
- `2026-10-16T02:34:31Z`: Unblocked: upstream fix is in the resolved dependencies.
- `2026-10-16T02:35:08Z`: Fixed upstream in DemoKit (#21, #22); the resolved DemoKit includes the fix.

---

## 75: Reach 120 fps in every demo

+++
status: closed
priority: medium
kind: enhancement
labels: area:renderer, effort:l, deferred
created: 2026-10-14T16:41:14Z
updated: 2026-11-12T04:31:38Z
closed: 2026-11-12T04:31:38Z
+++

Target: 120 fps (8.3 ms frames) on a ProMotion display in every demo. Some demos drop well below that.

Known so far:
- SceneKit Features with shadows on: about 31 fps (30 ms frames, 3.1 ms GPU). All 8 shadow views run: sun + spotlight + six for the red point light. Shadows are now off by default (#71).
- Imported Assets: about 90 fps before GPU skinning for shadow casters; CPU shadow prep went from 2.8 ms to 0.13 ms. Not re-measured since.
- The demo frame meter shows CPU frame time well above GPU time in several demos, so the main thread is probably the limit, not the GPU.

Likely CPU costs per frame: SceneGraphElement rebuilding element trees; meshEntries/bounds traversal; CPU deformation (Blinn-Phong skin/morph, deformed() copies); ShaderMaterialRenderer creating one RenderPipeline per entry; renderBatches grouping; SceneView reading bounds each frame for the viewpoint; SwiftUI updates from the DemoScene observation and frame-timing overlay.

Plan: measure each demo (CPU and GPU, Instruments time profile), list the top costs per demo, fix them one by one, and add a CLI timing mode (scenegraph-demos --bench <id>, see #73) to track regressions.

- `2026-10-15T19:45:35Z`: Looked at measuring headlessly: scenegraph-demos --render uses OffscreenRenderer, which skips SwiftUI, the display link and SceneView's per-frame work, the suspected main-thread costs. Punting: the target (120 fps on ProMotion) and the root causes need on-screen runs with Instruments, which opens windows. Unblocker: OK to run the demo app and profile it, or split out a --bench <id> CLI mode (renders N frames through the same per-frame path and reports CPU/GPU ms) as its own issue first.
- `2026-11-12T04:31:38Z`: Closed in deferred-issue cleanup: an open-ended performance goal. File specific slow paths (with measurements) as their own issues; #135 already covers the main CPU cost found.

---

## 76: Node opacity and fade actions

+++
status: closed
priority: medium
kind: feature
labels: effort:m, area:scenegraph
depends: 100
created: 2026-10-15T02:28:06Z
updated: 2026-10-15T19:52:16Z
closed: 2026-10-15T19:52:16Z
+++

SceneKit has SCNNode.opacity (inherited by children) and fadeIn/fadeOut/fadeOpacity actions. Nodes here have no opacity, so there are no fade actions either. Want: Node.opacity applied by every renderer, plus the fade actions. See docs/SceneKitComparison.md.

- `2026-10-15T12:02:24Z`: Depends on #100 (own Blinn-Phong).
- `2026-10-15T19:52:16Z`: Added Node.opacity (inherited), MeshEntry.opacity/isTransparent, Material.appliesNodeOpacity, fade actions, Blinn-Phong support, and ShaderMaterialTransforms.opacity (samples use it). PBR split out as #108.

---

## 77: Node flattenedClone

+++
status: closed
priority: low
kind: feature
labels: effort:s, area:scenegraph
created: 2026-10-15T02:28:06Z
updated: 2026-10-16T12:04:39Z
closed: 2026-10-16T12:04:39Z
+++

Missing SceneKit equivalents: clone()/flattenedClone(), childNode(withName:recursively:), replaceChildNode(_:with:), and enumerateHierarchy's stop flag. Want them on SceneGraph.Node and SceneGraph.visit. See docs/SceneKitComparison.md.

- `2026-10-15T03:10:47Z`: Done: clone(), childNode(withLabel:recursively:), replaceChild(_:with:), SceneGraph.traverse with skipChildren/stop. Left: flattenedClone (merging meshes needs matching vertex layouts).
- `2026-10-16T12:04:39Z`: Added Node.flattenedClone(): merges every visible mesh in the subtree into one mesh, with transforms baked into positions, normals and tangents. Each submesh keeps its material. Returns nil for mixed vertex layouts or skinned/morphed meshes. Tests did not compile before the change.

---

## 78: Node pivot

+++
status: closed
priority: low
kind: feature
labels: effort:s, area:scenegraph
created: 2026-10-15T02:28:07Z
updated: 2026-10-15T03:12:20Z
closed: 2026-10-15T03:12:20Z
+++

SCNNode.pivot offsets the node's rotation and scale origin. Nodes here have no pivot, so you have to add an extra parent node. Want a pivot transform applied before the local transform. See docs/SceneKitComparison.md.

---

## 79: Transform helpers: Euler angles, world setters, space conversion, look(at:)

+++
status: closed
priority: medium
kind: enhancement
labels: effort:m, area:scenegraph
depends: 97
created: 2026-10-15T02:28:07Z
updated: 2026-10-15T19:35:14Z
closed: 2026-10-15T19:35:14Z
+++

Missing SceneKit equivalents: eulerAngles; settable worldPosition/worldOrientation/worldTransform; convertPosition/convertVector/convertTransform(from:/to:); and a one-shot look(at:up:localFront:) that targets a point. Today look-at only exists as a constraint on a node. See docs/SceneKitComparison.md.

- `2026-10-15T02:31:16Z`: Related: #97 (GeometryLite3D has Euler and LookAt).
- `2026-10-15T02:35:20Z`: Depends on #97: build these helpers on GeometryLite3D (Euler, LookAt, matrix accessors), adding what is missing there first, not as new local math in MSSG.
- `2026-10-15T19:35:14Z`: Added NodeSpace.swift: eulerAngles, settable worldTransform/worldPosition/worldOrientation, convertPosition/convertVector/convertTransform(from:/to:), look(at:up:localFront:). Built on GeometryLite3D Euler, Transform3D and lookRotation.

---

## 80: Shape options: segment counts, box chamfer, geodesic sphere, plane corner radius

+++
status: closed
priority: low
kind: enhancement
labels: effort:m, area:scenegraph
milestone: Physics-and-Scene
created: 2026-10-15T02:28:07Z
updated: 2026-11-23T03:00:28Z
closed: 2026-11-23T03:00:28Z
+++

SceneGraph.Shape has no segment counts, no box chamfer radius, no geodesic sphere and no plane corner radius. See docs/SceneKitComparison.md. Text options are split to #632.

SwiftMesh has none of these meshes, so they would be built in Shape.swift like tube and pyramid. Shape uses synthesized Codable, which does not default missing keys: new associated values on .box/.sphere/.plane break loading existing archives and about 18 pattern matches unless Shape gets a hand-written Codable.

Decided (2026-11-23): new associated values with defaults on the existing cases (not new .roundedBox/.geodesicSphere/.roundedPlane cases), plus a hand-written Codable that keeps old archives loading.

---

## 81: New shapes: tube, pyramid, floor, extruded Bézier path

+++
status: closed
priority: low
kind: feature
labels: effort:m, area:scenegraph
created: 2026-10-15T02:28:07Z
updated: 2026-10-24T15:07:59Z
closed: 2026-10-24T15:07:59Z
+++

SceneKit has SCNTube, SCNPyramid, SCNFloor (infinite, with optional reflections) and SCNShape (an extruded Bézier path). Shape has none of them. See docs/SceneKitComparison.md.

- `2026-11-16T20:14:04Z`: Related: #407 (path and spline nodes) could share the same spline type.

---

## 82: GPU tessellation and adaptive subdivision

+++
status: closed
priority: low
kind: feature
labels: effort:l, area:renderer, deferred
created: 2026-10-15T02:28:07Z
updated: 2026-11-12T04:31:40Z
closed: 2026-11-12T04:31:40Z
+++

SceneKit has subdivisionLevel, wantsAdaptiveSubdivision, the SCNGeometryTessellator and edge creases. There is no equivalent here. See docs/SceneKitComparison.md.

- `2026-10-15T03:24:47Z`: Done: CPU Loop subdivision (MetalMesh.subdivided(levels:smooth:), Node.subdivisionLevel), welding seams so they stay closed. Left: GPU tessellation (SCNGeometryTessellator), adaptive subdivision, edge creases.
- `2026-11-12T04:31:40Z`: Closed in deferred-issue cleanup: leftover SceneKit parity (GPU tessellation, adaptive subdivision, edge creases) with no use case; CPU subdivision is done.

---

## 83: Blinn-Phong material: normal maps, emission, cull mode

+++
status: closed
priority: medium
kind: enhancement
labels: effort:m, area:renderer
depends: 100
created: 2026-10-15T02:28:07Z
updated: 2026-10-15T19:43:07Z
closed: 2026-10-15T19:43:07Z
+++

BlinnPhongMaterial has only ambient, diffuse and specular color sources and shininess. It has no normal map, no emission, and no double-sided/cull mode setting. Transparency is #36. See docs/SceneKitComparison.md.

- `2026-10-15T02:31:16Z`: Related: #36.
- `2026-10-15T12:02:24Z`: Depends on #100 (own Blinn-Phong).
- `2026-10-15T19:43:07Z`: Added emission (color or tinted texture), normalMap (tangent frame from screen derivatives, +Y up) and cullMode (CCW front; mirrored transforms flip winding) to BlinnPhongSceneMaterial. Tests cover emission, a +X normal map and both cull modes; the bitangent sign (+Y vs -Y green) is not covered by a test.

---

## 84: Material settings: blend modes, depth read/write, color write mask, wireframe

+++
status: closed
priority: medium
kind: feature
labels: effort:l, area:renderer
created: 2026-10-15T02:28:07Z
updated: 2026-10-15T20:22:03Z
closed: 2026-10-15T20:22:03Z
+++

SceneKit materials have blendMode (alpha, add, subtract, multiply, screen, replace), writesToDepthBuffer/readsFromDepthBuffer, colorBufferWriteMask and fillMode .lines. Here only ShaderMaterial.isTransparent and PBR alphaMode exist. Want these settings to work across the material families. See docs/SceneKitComparison.md.

- `2026-10-15T20:22:03Z`: Added MaterialRenderState (blendMode alpha/add/subtract/multiply/screen/replace, writes/readsFromDepthBuffer, colorWriteMask, fillMode) on BlinnPhongSceneMaterial and ShaderMaterial. Blend modes that mix with the background make the material transparent (draw order). PBR split out as #114 (needs MetalSprocketsPBR hooks).

---

## 85: Shader modifiers

+++
status: open
priority: low
kind: feature
labels: effort:xl, area:renderer
milestone: Assets-and-Materials
created: 2026-10-15T02:28:07Z
updated: 2026-11-23T02:14:51Z
+++

SceneKit shader modifiers inject code at geometry, surface, lighting and fragment entry points of the built-in materials. ShaderMaterial (like SCNProgram) replaces the whole shader. Want a way to tweak the built-in Blinn-Phong/PBR shading without rewriting it. See docs/SceneKitComparison.md.

---

## 86: Light gaps: ambient node, attenuation, temperature, IES and area lights

+++
status: closed
priority: low
kind: feature
labels: effort:l, area:renderer, subtask, lighting
milestone: Rendering
created: 2026-10-15T02:28:07Z
updated: 2026-11-21T01:58:39Z
closed: 2026-11-21T01:58:39Z
+++

Missing SceneKit equivalents: an ambient light type as a node (today it is per renderer: BlinnPhongMaterialRenderer.ambientLightColor), attenuationStartDistance and attenuationFalloffExponent, color temperature, and IES, area and probe lights. See docs/SceneKitComparison.md.

- `2026-11-17T17:51:39Z`: Related: #497, #509.
- `2026-11-21T01:58:39Z`: Done: Light.temperature (kelvin; 6500 K is white) and Light.attenuation (SceneKit start, end and falloff exponent, passed to every renderer through LightingLight, which grows from 80 to 96 bytes). Split or covered elsewhere: the ambient light node is #602, IES is #497, area lights are #509, probes are #530 and #532.

---

## 87: Orthographic cameras

+++
status: closed
priority: medium
kind: feature
labels: effort:s, area:renderer
created: 2026-10-15T02:28:07Z
updated: 2026-10-15T19:48:51Z
closed: 2026-10-15T19:48:51Z
+++

GeometryLite3D only has PerspectiveProjection, so there is no orthographic camera. The glTF and Model I/O loaders skip orthographic cameras with a warning. Needs a projection type in GeometryLite3D first. Also unblocks part of #54. See docs/SceneKitComparison.md.

- `2026-10-15T02:31:16Z`: Related: #97 (orthographic projection belongs in GeometryLite3D), #54.
- `2026-10-15T13:29:45Z`: Blocked on GeometryLite3D #1 (OrthographicProjection).
- `2026-10-15T19:22:45Z`: Unblocked: GeometryLite3D now has OrthographicProjection (used for directional shadows since #97).
- `2026-10-15T19:48:52Z`: Camera already took any ProjectionProtocol, so OrthographicProjection rendered; added a render test. glTF orthographic cameras now load (ymag as halfHeight, xmag ignored like SceneKit). Model I/O orthographic cameras are still skipped: MDLCamera has no orthographic size.

---

## 88: Shadow gaps: cascades, per-light settings

+++
status: closed
priority: low
kind: enhancement
labels: effort:l, area:renderer
milestone: Rendering
created: 2026-10-15T02:28:07Z
updated: 2026-11-23T03:12:27Z
closed: 2026-11-23T03:12:27Z
+++

Shadows have no cascades and no per-light resolution or bias; these are global settings on Shadows. Shadow color, softness and Light.castsShadow are done. See docs/SceneKitComparison.md.

Notes:
- All lights share one depth2d_array, so every slice is the same size. Per-light resolution means a sub-rectangle of a slice, or one texture per light.
- Lighting::shadow multiplies every slice a light owns. With cascades the shader must pick the finest cascade containing the point (MetalSprocketsLighting.h and ShadowMask.metal). Bias and PCF softness must scale per cascade, and transitions should not seam (from #502).
- Per-light bias is easy: the depth pass already draws one pass per slice.

Decided (2026-11-23):
- Where do the settings live? Decision: an optional Light.ShadowSettings (cascadeCount, splitFactor, resolutionScale, depthBias, slopeScale); nil uses the Shadows defaults.
- Per-light resolution as sub-rectangles of the shared array (only smaller than Shadows.resolution)? Decision: yes.
- Blend or hard-switch between cascades? Decision: blend over about 10% of a cascade's depth range.

---

## 89: Animation gaps: events, autoreverse, repeat count, timing, key-path targets

+++
status: closed
priority: low
kind: enhancement
labels: effort:l, area:animation
created: 2026-10-15T02:28:08Z
updated: 2026-10-15T03:07:43Z
closed: 2026-10-15T03:07:43Z
+++

AnimationClip/AnimationPlayer has no animation events, no autoreverse, no fixed repeat count (only looping), and no Bézier timing functions. Channels can target only translation, rotation, scale and morph weights, not material, light or camera properties. See docs/SceneKitComparison.md.

---

## 90: Action gaps: reversed, speed, random wait, action(forKey:), Euler rotate, timing function

+++
status: closed
priority: low
kind: enhancement
labels: effort:s, area:animation
created: 2026-10-15T02:28:08Z
updated: 2026-10-15T02:56:51Z
closed: 2026-10-15T02:56:51Z
+++

Missing SCNAction features: reversed(), per-action and per-node speed, wait(duration:withRange:), an action(forKey:) getter, rotateBy/rotateTo with Euler angles, and a custom timingFunction. See docs/SceneKitComparison.md.

---

## 91: Constraint gaps: acceleration, slider, influence factor, enabled flag

+++
status: closed
priority: low
kind: feature
labels: effort:m, area:scenegraph
created: 2026-10-15T02:28:08Z
updated: 2026-10-15T23:42:34Z
closed: 2026-10-15T23:42:34Z
+++

Missing: SCNReplicatorConstraint, SCNAccelerationConstraint, SCNSliderConstraint, SCNAvoidOccluderConstraint and SCNTransformConstraint; influenceFactor, isEnabled and isIncremental; and billboard with any set of free axes (today only .all or .y). IK is #57. See docs/SceneKitComparison.md.

- `2026-10-15T02:31:16Z`: Related: #57 (IK).
- `2026-10-15T03:17:39Z`: Done: replicator, avoidOccluder, transform constraints, and billboard with any set of free axes. Left: acceleration (needs frame time passed to applyConstraints and per-node state), slider (needs physics, #38), and influenceFactor/isEnabled/isIncremental (Constraint is an enum; these need a wrapper type, which is an API decision).
- `2026-10-15T21:33:11Z`: Reviewed what is left (acceleration, slider, influenceFactor/isEnabled/isIncremental). Punting: each changes public API. influenceFactor/isEnabled/isIncremental need Constraint to become a wrapper (e.g. struct Constraint { kind; influence; isEnabled; isIncremental }) or new enum cases; acceleration needs applyConstraints(pointOfView:deltaTime:) plus per-node velocity state; slider can now use physics (#38 closed) but needs a collision query API from the physics module. Unblocker: OK to (1) turn Constraint into a struct wrapping today's enum as 'kind', with influence/isEnabled/isIncremental fields, and (2) add deltaTime to applyConstraints?
- `2026-10-15T21:58:16Z`: No API consumers: public API can change freely. Go ahead with a Constraint wrapper struct and a deltaTime argument on applyConstraints; no unblocker needed.
- `2026-10-15T23:42:34Z`: Done: Constraint is now a struct (kind, influenceFactor, isEnabled) with static factories per kind; new acceleration kind; applyConstraints(pointOfView:deltaTime:). Slider and isIncremental split to a new issue.

---

## 92: Morph targets: names and normalized mode

+++
status: closed
priority: low
kind: enhancement
labels: effort:s, area:animation
created: 2026-10-15T02:28:08Z
updated: 2026-10-15T02:58:08Z
closed: 2026-10-15T02:58:08Z
+++

SCNMorpher can set weights by target name and has a normalized calculation mode. Here morphWeights are by index only, and blending is always additive. See docs/SceneKitComparison.md.

---

## 93: Hit-test gaps: options, segment and subtree tests, richer results

+++
status: closed
priority: low
kind: enhancement
labels: effort:m, area:scenegraph
created: 2026-10-15T02:28:08Z
updated: 2026-10-15T03:03:32Z
closed: 2026-10-15T03:03:32Z
+++

SceneGraph.hitTest always tests both faces, returns every hit, and runs on the whole graph with an infinite ray. Missing: SceneKit options (backFaceCulling, boundingBoxOnly, firstFoundOnly), segment tests, tests on one subtree, and local coordinates, barycentrics and texture coordinates in Hit. See docs/SceneKitComparison.md.

---

## 94: Scene queries: project/unproject point, frustum queries

+++
status: closed
priority: medium
kind: feature
labels: effort:s, area:scenegraph
created: 2026-10-15T02:28:08Z
updated: 2026-10-15T02:52:11Z
closed: 2026-10-15T02:52:11Z
+++

Missing SceneKit renderer APIs: projectPoint, unprojectPoint (Ray(viewPoint:) covers part of this), nodesInsideFrustum(of:) and isNode(_:insideFrustumOf:). Frustum culling exists but is internal to the Blinn-Phong renderer. See docs/SceneKitComparison.md.

- `2026-10-15T02:31:17Z`: Related: #97 (frustum test could move to GeometryLite3D).

---

## 95: SceneView / SceneGraphElement have no multisample antialiasing (MSAA)

+++
status: closed
priority: low
kind: enhancement
labels: effort:l, area:renderer
milestone: Rendering
created: 2026-10-15T02:28:08Z
updated: 2026-11-20T06:32:25Z
closed: 2026-11-20T06:30:49Z
+++

`SceneView` / `SceneGraphElement` have no multisampling. `Sources/SceneSprockets` has no `sampleCount` or `.msaa` setting. The lower-level `PBRScene` in MetalSprocketsPBR already supports one (`PBRScene.sampleCount`, which uses `.msaa(sampleCount:)` in `Sources/MetalSprocketsPBR/PBRScene.swift`), and `AntialiasingTests` covers it there. See docs/SceneKitComparison.md (compare SceneKit's `antialiasingMode`).

## Things to handle
- Several passes read scene depth: the shadow mask, fog, AO and soft particles. They need resolved depth or multisample-aware depth.
- Check that the resolve works with transparent draws.
- Use alpha-to-coverage for alpha-masked materials.

## History
- Delegate callbacks (`sceneView(didApplyConstraintsAtTime:)`), the `showsStatistics` overlay and `SceneGraph.statistics` were done under this issue earlier.
- The prepare/precompile step was split out into #597.

- `2026-10-15T03:09:12Z`: Done: SceneViewDelegate.sceneView(didApplyConstraintsAtTime:), SceneView.Options.showsStatistics overlay, SceneGraph.statistics. Not verified on screen (did not run the app). Left: MSAA (the shadow and fog passes read depth, so they would need resolved or multisample-aware depth) and a prepare step.
- `2026-11-17T18:26:19Z`: From #503 (closed): when adding MSAA, verify the resolve with transparent draws, alpha-to-coverage for alpha-masked materials, and that depth-reading passes (shadow mask, fog, AO, soft particles) use resolved or multisample-aware depth.
- `2026-11-20T06:03:27Z`: Split: the prepare/precompile step is now tracked in #597. This issue now covers only MSAA.
- `2026-11-20T06:30:49Z`: SceneView.sceneAntialiasing(sampleCount:) and SceneGraphElement(sampleCount:). The scene pass draws multisampled and resolves color, and also depth (max filter, reversed depth) when later passes read it, so the shadow mask, fog and AO see resolved depth. Transparent draws are in the scene pass, before the resolve. Follow-ups: alpha-to-coverage and soft particles under MSAA, filed separately.

---

## 96: Sort transparent entries back to front

+++
status: closed
priority: medium
kind: enhancement
labels: effort:m, area:renderer
created: 2026-10-15T02:28:08Z
updated: 2026-10-15T02:51:27Z
closed: 2026-10-15T02:51:27Z
+++

No renderer sorts transparent entries back to front; you have to use renderingOrder by hand. ShaderMaterial with isTransparent is not sorted, and Blinn-Phong has no transparency yet (#36). See docs/SceneKitComparison.md.

- `2026-10-15T02:31:17Z`: Related: #36.

---

## 97: Use GeometryLite3D for transforms and other math

+++
status: closed
priority: high
kind: enhancement
labels: effort:m, area:scenegraph
created: 2026-10-15T02:28:44Z
updated: 2026-10-15T19:10:52Z
closed: 2026-10-15T19:10:52Z
+++

MSSG reimplements math that GeometryLite3D already has, or should have. Move it to GeometryLite3D and use it from there.

Already in GeometryLite3D but duplicated here:
- SIMD4.xyz: private copies in HitTest.swift and Constraint.swift; many places spell out SIMD3(m.columns.3.x, m.columns.3.y, m.columns.3.z) instead (SceneGraphRenderer, Culling, BlinnPhongMaterialRenderer, ShaderMaterial, Shadows, PBRSceneGraph, HitTest).
- LookAt: SceneView.swift has its own lookAt(eye:target:up:); Constraint.swift has lookRotation.
- Euler: exists in GeometryLite3D; MSSG has no Euler API (#79).

Candidates to add to GeometryLite3D, then use here:
- TRS (SceneGraph.TRS) on top of TransformComponents/decompose.
- BoundingBox.union (Bounds.swift).
- Ray and ray/triangle and ray/box tests (HitTest.swift).
- Frustum test (Culling.swift isInFrustum).
- Projection helpers in Shadows.swift: viewMatrix(eye:forward:), perspective(fieldOfView:near:far:), orthographic(halfSize:near:far:), the reversedDepth matrix (SceneGraphRenderer.swift), and an orthographic ProjectionProtocol type (#87).
- Matrix accessors such as translation/position of a float4x4.

\- `2026-10-15T02:31:17Z`: Related: #79, #87, #94.
\- `2026-10-15T13:29:45Z`: Done here: GeometryLite3D's SIMD4.xyz replaces the private copies and the spelled-out columns.3 positions (except PBRSceneGraph.swift, where MetalSprocketsPBR's own public xyz makes it ambiguous); LookAt.cameraMatrix replaces SceneView's lookAt. The rest needs GeometryLite3D first, filed there: #1 OrthographicProjection, #2 float4x4 translation/normal matrix, #3 BoundingBox helpers, #4 Ray and intersections, #5 frustum test, #6 projection/view helpers, #7 TRS, #8 quaternion look rotation.
\- `2026-10-15T18:54:18Z`: GeometryLite3D now has the missing pieces (upstream #1–#8 done; BoundingBox3D rename and union adopted in 6fa9359e). Remaining work, one step at a time:
1. float4x4.normalMatrix: replace normalMatrix() in BlinnPhongMaterialRenderer.swift and .inverse.transpose in ShaderMaterial.swift.
2. simd_quatf.lookRotation: replace the private lookRotation in Constraint.swift.
3. OrthographicProjection: replace orthographic(halfSize:near:far:) in Shadows.swift; also check viewMatrix(eye:forward:), perspective(...), and the reversedDepth matrix in SceneGraphRenderer.swift against Projection/ViewProjection.
4. Ray3D: replace HitTest.Ray and the private triangle and slab tests in HitTest.swift. HitTest.Ray is public API.
5. Frustum and ViewProjection: replace the frustum tests in Culling.swift and Queries.swift, and project/unproject/ray in Queries.swift. The reversed-depth convention must match the renderer.
6. Transform3D: replace SceneGraph.TRS (public API; keep a typealias?). Transform3D(matrix:) returns nil for lossy matrices, but TRS(matrix:) falls back to identity. Decide which behaviour callers get.

- `2026-10-15T19:03:42Z`: Step 4 (Ray3D) is blocked on GeometryLite3D #33 (box test returns nil from inside the box), #34 (NaN for axis-parallel rays on a face plane) and #35 (fixed epsilon misses small triangles). The public SceneGraph.Ray(viewPoint:...) also works out reversed depth by itself, but Ray3D needs a flag or a ViewProjection.
- `2026-10-15T19:10:52Z`: Done except Ray3D, split out as #107.
- `2026-10-15T21:58:17Z`: No API consumers: public API can change freely. Replace HitTest.Ray and SceneGraph.TRS outright; no typealias needed.
- `2026-10-15T22:00:46Z`: Correction: do NOT add typealiases or deprecations to keep old callers working. Break the API and update all callers. Replace SceneGraph.TRS and HitTest.Ray outright.

---

## 98: Demo: "Introduction to MSSG" keynote-style presentation

+++
status: closed
priority: medium
kind: feature
labels: area:demo, effort:l
created: 2026-10-15T02:37:51Z
updated: 2026-10-16T01:55:15Z
closed: 2026-10-16T01:55:15Z
+++

A demo that presents MSSG like an Apple WWDC keynote, built entirely with MSSG. Slides and transitions are scenes, not SwiftUI views.

- Look: black or dark gradient background, large clean titles (Shape.text), one idea per slide, cinematic camera moves between slides.
- Content: one slide per feature (scene graph, shapes, Blinn-Phong and PBR materials, lights and shadows, fog and environment, actions, Transaction, constraints, animation blending, morphing and skinning, glTF and Model I/O import, hit testing, SceneView), each showing the feature live.
- Navigation: next/previous with arrow keys and click, plus auto-advance. Transitions use actions and Transaction (camera fly-throughs, fades once #76 lands).
- Lives in the demo package with the other demos, runnable from the app and from scenegraph-demos.

Gaps it may hit: text styling (#80), node opacity for fades (#76), post-processing such as bloom (#45).

- `2026-10-15T20:27:29Z`: Added KeynoteDemo ("Introduction to SceneGraph", first in the catalog): 10 slides along +X, camera flights with Transaction, slide cross-fades with node opacity, Next/Previous toolbar actions on the arrow keys, click to advance, Auto-advance parameter. DemoAction gained a key shortcut and DemoScene.usesSceneCamera turns off user camera control. Slides for the remaining listed features are #115.
- `2026-10-15T21:10:39Z`: Reopened: slides should also show actual code, keynote style — a short Swift snippet beside each live feature (for example the Node/action/constraint calls that build what is on screen). Open question: render code as 3D text (Shape.text, monospaced font, maybe syntax colors per token) or as a textured quad from a rendered image; either way it should be built from scene graph features. Missing slides are still #115.
- `2026-10-16T00:03:20Z`: Code panels added: CodePanel renders a syntax-highlighted Swift snippet with SwiftUI ImageRenderer into a texture on a plane (emission + diffuse alpha). Every feature slide shows the code behind it. Camera moved back to fit the panels. scenegraph-demos --render gained --slide N; DemoSnapshot uses the scene camera when usesSceneCamera is set.

---

## 99: Blinn-Phong crashes when no light reaches a batch

+++
status: closed
priority: high
kind: bug
labels: area:renderer, effort:xs
created: 2026-10-15T02:44:10Z
closed: 2026-10-15T02:44:10Z
+++

When light category masks leave a Blinn-Phong batch with no lights (for example only a light with lightCategoryBitMask 0b10 and a mesh in category 1), BlinnPhongMaterialRenderer passes an empty array to Lighting, which asserts (MetalSprocketsAddOns Lighting.swift:62). Seen while rendering SceneKit Features with only the red light visible.

---

## 100: Own Blinn-Phong material, renderer and shaders (stop using AddOns')

+++
status: closed
priority: high
kind: enhancement
labels: area:renderer, effort:l
created: 2026-10-15T12:02:03Z
updated: 2026-10-15T12:18:52Z
closed: 2026-10-15T12:18:52Z
+++

Decision on #36 (2026-10-14): bring Blinn-Phong into this repo and stop using BlinnPhongMaterial, BlinnPhongShader and Lighting from MetalSprocketsAddOns.

Scope:
- A Blinn-Phong material type in MetalSprocketsSceneGraph (ambient, diffuse, specular as color or texture; shininess), replacing AddOns' BlinnPhongMaterial everywhere (renderer, ModelIO loader, tests, demos).
- Shaders in MetalSprocketsSceneGraphShaders: directional, point and spot lights with node orientation, range and cone falloff; instanced and non-instanced paths; reversed depth.
- BlinnPhongMaterialRenderer keeps culling, front-to-back sorting, instancing and the CPU deformation fallback.
- Same output as today for existing scenes (golden images or pixel tests before and after).

Unblocks: #36 (opacity and transparency), #71 (per-light shadows sampled in the fragment shader), #83 (normal maps, emission, cull mode), the Blinn-Phong half of #76 (node opacity), and GPU skinning/morphing for Blinn-Phong.

---

## 101: Extruded text meshes have zero-length normals

+++
status: closed
priority: medium
kind: bug
labels: area:scenegraph, effort:s
created: 2026-10-15T12:18:52Z
updated: 2026-10-15T19:31:18Z
closed: 2026-10-15T19:31:18Z
+++

SceneGraph.Shape.text("SceneGraph", fontName: "Helvetica-Bold") from SwiftMesh's extrudedText has 296 of 6186 vertices with zero-length normals, all in glyphs with holes (e, a, p). The old AddOns Blinn-Phong shader normalized them to NaN and drew those glyphs white; the in-repo shader (#100) now falls back to the face normal, but PBR and ShaderMaterial still get zero normals. Other shapes are fine. Fix in SwiftMesh's text extrusion (or recompute missing normals in Shape.metalMesh).

- `2026-10-15T19:31:18Z`: Worked around in Shape.mesh() by triangulating extruded text before adding flat normals; planar UVs now cover hole corners too. Root cause filed as SwiftMesh #171.

---

## 102: PBR: sample shadows per light in the shader

+++
status: closed
priority: medium
kind: enhancement
labels: area:renderer, effort:m
created: 2026-10-15T12:36:55Z
updated: 2026-10-16T12:13:29Z
closed: 2026-10-16T12:13:29Z
+++

Since #71, Blinn-Phong samples each light's shadow slices while shading, so a light only darkens what it lights. PBR meshes still go through the screen-space mask, which multiplies every light's shadow and darkens the whole pixel: surfaces facing away from a shadow-casting light, or outside its category, are darkened anyway (the original #71 bug). Fix: pass SceneGraphRenderContext.shadow and lightShadowSlices into MetalSprocketsPBR's lighting and scale each PBRLight's contribution by its own shadow (upstream change), then mark PBRSceneMaterial with SamplesShadowsInShader. ShaderMaterial could get a helper for the same.

- `2026-10-15T19:43:58Z`: Checked MetalSprocketsPBR (9b5495b): PBRLight and the lighting shader have no shadow input. Punting: the fix is an upstream shader/API change that then has to be released before MSSG can use it. Filed as MetalSprocketsPBR #14. Unblocker: implement #14 there (or tell me to do it in that repo), then this is wiring plus SamplesShadowsInShader.
- `2026-10-16T02:34:31Z`: Unblocked: upstream fix is in the resolved dependencies.
- `2026-10-16T02:39:20Z`: Checked MetalSprocketsPBR #14 (PBRShadows, PBRLight.shadowSliceStart/Count). The wiring is straightforward: build PBRShadows from context.shadow, using the submission's depth texture and our greaterEqual sampler, and set the slices on each PBRLight. Punting: PBRShadows has no intensity or color, so PBR would lose SceneGraphShadows.intensity (default 0.6) and color, which the screen-space mask supports today. Filed MetalSprocketsPBR#17. Unblocker: land #17, or accept full-strength, untinted PBR shadows.
- `2026-10-16T12:07:45Z`: Unblocked: MetalSprocketsPBR#17 landed.
- `2026-10-16T12:13:29Z`: PBRSceneMaterial is now SamplesShadowsInShader. PBRMaterialRenderer passes SceneGraphShadows to MetalSprocketsPBR's PBRShadows (map for the current submission, slices, softness, intensity, color), and sets each PBRLight's shadow slices. Used in both the main pass and the transmission pre-pass. Test pbrShadowsDimOnlyTheirOwnLight fails before the change (the fill light was darkened by the sun's screen-space shadow).

---

## 103: Move the particle engine into its own target

+++
status: closed
priority: low
kind: task
labels: area:renderer, effort:s
created: 2026-10-15T13:22:15Z
updated: 2026-10-15T23:44:52Z
closed: 2026-10-15T23:44:52Z
+++

Split the particle simulation (ParticleSystem: emission, integration, size and color over life, SplitMix64) out of MetalSprocketsSceneGraph into its own target (e.g. MetalSprocketsParticles) that depends only on simd, not on the scene graph. Make advance(by:emitterTransform:), instances() and the particle list public there. MetalSprocketsSceneGraph depends on it and keeps the scene integration: Node.particleSystems, SceneGraph.advanceParticles(by:), visibleParticleSystems() and ParticlesElement drawing. Keep SceneGraph.ParticleSystem as a typealias so callers do not change.

- `2026-10-15T21:58:17Z`: No API consumers: public API can change freely. The SceneGraph.ParticleSystem typealias is optional.
- `2026-10-15T22:00:46Z`: Correction: do NOT add typealiases or deprecations to keep old callers working. Break the API and update all callers. No SceneGraph.ParticleSystem typealias.

---

## 104: Move the audio engine into its own target

+++
status: closed
priority: low
kind: task
labels: area:audio, effort:s
created: 2026-10-15T13:22:24Z
updated: 2026-10-15T23:47:16Z
closed: 2026-10-15T23:47:16Z
+++

Split the positional audio engine out of MetalSprocketsSceneGraph into its own target (e.g. MetalSprocketsAudio) that depends only on AVFAudio and simd, not on the scene graph: AudioPlayer (buffer or file, loops, volume) and a spatial mixer (AVAudioEngine plus AVAudioEnvironmentNode) with an API to attach/detach players, set each player's position, pause/resume, and set the listener transform. MetalSprocketsSceneGraph depends on it and keeps the scene integration: Node.audioPlayers and SceneAudio.update(sceneGraph:listener:) (walk the graph, push world positions, pause players on hidden nodes, detach removed ones), plus SceneView(audio:). Keep SceneGraph.AudioPlayer as a typealias so callers do not change. Same shape as #103.

- `2026-10-15T21:58:17Z`: No API consumers: public API can change freely. The SceneGraph.AudioPlayer typealias is optional.
- `2026-10-15T22:00:46Z`: Correction: do NOT add typealiases or deprecations to keep old callers working. Break the API and update all callers. No SceneGraph.AudioPlayer typealias.

---

## 105: Move each material renderer into its own target

+++
status: closed
priority: low
kind: task
labels: area:renderer, effort:m
created: 2026-10-15T13:23:03Z
updated: 2026-10-16T02:25:52Z
closed: 2026-10-16T02:25:52Z
+++

Split the material families out of MetalSprocketsSceneGraph so apps link only what they use:
- MetalSprocketsSceneGraphBlinnPhong: BlinnPhongSceneMaterial, BlinnPhongMaterialRenderer, BlinnPhongSceneGraphElement, BlinnPhong.metal.
- MetalSprocketsSceneGraphPBR: PBRSceneMaterial, PBRMaterialRenderer, PBRNodeLayout, PBRSceneGraphModelBuilder, environment background (the only part needing MetalSprocketsPBR).
- Flat/unlit and custom-shader materials: ShaderMaterial, ShaderMaterialRenderer and their sample shaders (or a 'Flat' unlit material if one is added).
The core keeps SceneGraph, SceneGraphElement, the SceneGraphMaterialRenderer and SceneGraphBackgroundRenderer protocols, shadows, fog, post-processing and particles drawing.

Needs public API that is internal today: SamplesShadowsInShader, SceneGraphShadows.Sampling fields, SceneGraphRenderContext.shadow/lightShadowSlices, MeshEntry.deformed, culledMeshEntries/sortedFrontToBack/groupedByVertexDescriptor, and per-target shader bundles. Loaders that pick materials (ModelIOSceneGraph .pbr/.blinnPhong, GLTFSceneGraph uses PBR) need to move with or depend on the right renderer target. SceneView's default renderers (Blinn-Phong + PBR) would move to the UI layer or be passed in. Note: this reverses part of the earlier single-target merge for the renderers only.

- `2026-10-15T23:52:40Z`: Done: MetalSprocketsSceneGraphPBR target with PBRSceneMaterial, PBRMaterialRenderer, PBRNodeLayout, the glTF loader and the Model I/O loader. The core no longer depends on MetalSprocketsPBR, MetalSprocketsGLTF or SwiftGLTF. SceneView's default renderers are now Blinn-Phong only; pass PBRMaterialRenderer for PBR. Left: Blinn-Phong and ShaderMaterial targets. They need SceneView's default renderer, Shadows.swift, MaterialRenderState and Node.swift untangled, many internal render helpers made public, and a decision on shaders: keep BlinnPhong.metal and ShaderMaterialSamples.metal in the shared MetalSprocketsSceneGraphShaders bundle, or give each target its own bundle.
- `2026-10-16T02:25:52Z`: Done: MetalSprocketsSceneGraphBlinnPhong and MetalSprocketsSceneGraphShaderMaterial targets. SceneView.renderers is now required. Shaders stay in the shared MetalSprocketsSceneGraphShaders bundle. MetalSprocketsSceneGraphPBR depends on Blinn-Phong for the Model I/O loader. Made public: SamplesShadowsInShader, SceneGraphShadowMap (read-only parts), SceneGraphShadows.Sampling fields (read-only), materialDraw, materialRenderState, vertexBuffers, culledMeshEntries, sortedFrontToBack, groupedByVertexDescriptor.

---

## 106: Make API more SceneKit-like

+++
status: closed
priority: medium
kind: enhancement
labels: effort:xl, area:scenegraph, deferred
created: 2026-10-15T13:24:33Z
updated: 2026-11-12T04:31:37Z
closed: 2026-11-12T04:31:37Z
+++

Move the public API closer to SceneKit's model so it is simple and easy to use. Goal: a newcomer who knows SceneKit can build and render a scene with little boilerplate. This is an ongoing direction, not a single change.

- `2026-10-15T19:23:06Z`: Ongoing direction; split concrete changes into their own issues.
- `2026-11-07T17:56:37Z`: Related: #312 (SceneKit-style configurable camera control).
- `2026-11-12T04:31:37Z`: Closed in deferred-issue cleanup: an ongoing direction, not an actionable issue. Concrete SceneKit-parity changes have their own issues.

---

## 107: Hit testing has its own ray type and intersection code

+++
status: closed
priority: medium
kind: enhancement
labels: area:scenegraph, effort:s
created: 2026-10-15T19:07:12Z
updated: 2026-10-15T19:21:21Z
closed: 2026-10-15T19:21:21Z
+++

HitTest.swift has SceneGraph.Ray and private Möller–Trumbore, slab and box-entry tests. GeometryLite3D has Ray3D with intersect(triangle:) and intersect(box:), but they cannot replace ours until GeometryLite3D #33 (nil when the ray starts inside the box), #34 (NaN for axis-parallel rays on a face plane) and #35 (fixed epsilon misses small triangles) are fixed. SceneGraph.Ray(viewPoint:viewSize:cameraMatrix:projectionMatrix:) is public and works out reversed depth by itself; Ray3D needs a reversedDepth flag or a ViewProjection. Split out of #97.

- `2026-10-15T19:21:21Z`: Done with GeometryLite3D 0.2.3.

---

## 108: PBR meshes ignore node opacity

+++
status: closed
priority: medium
kind: enhancement
labels: area:renderer, effort:m
created: 2026-10-15T19:51:39Z
updated: 2026-10-15T20:18:13Z
closed: 2026-10-15T20:18:13Z
+++

Node.opacity (#76) fades Blinn-Phong and ShaderMaterial meshes, but PBRSceneMaterial has appliesNodeOpacity false, so PBR meshes stay opaque during fades. PBRMaterial is a class with a resource buffer built once, and PBRModel draws blended materials in different passes, so applying opacity means a per-node material copy with a scaled baseColorFactor alpha and alphaMode blend, and a model rebuild when an entry crosses opacity 1. A per-instance opacity input in MetalSprocketsPBR would avoid both.

- `2026-10-15T20:12:56Z`: Related: #110 (fade demo should note PBR is excluded until this lands).
- `2026-10-15T20:18:13Z`: PBRSceneMaterial applies node opacity: fading entries are built with a blended copy (alpha scaled) and per-frame opacity goes through PBRRenderer.materialOverrides, so the model only rebuilds when an entry starts or stops fading. Node.opacity now bumps the transform revision instead of structure. Masked materials lose their cutoff while fading.

---

## 109: Scene graph lights and shadow maps come from MetalSprocketsAddOns

+++
status: closed
priority: medium
kind: task
labels: area:renderer, effort:m
created: 2026-10-15T20:07:48Z
updated: 2026-10-15T20:55:19Z
closed: 2026-10-15T20:55:19Z
+++

MSSG's core types depend on MetalSprocketsAddOns: Light (and its type enum) is the C struct from MetalSprocketsAddOnsShaders/Lighting.h, used by Node.Content.light, SceneGraphRenderer, Shadows, BlinnPhong and the glTF/Model I/O loaders. Shadows use AddOns' ShadowMap and ShadowContext (requiredColorUsage/requiredDepthUsage), and ShadowCasterDepthPass mirrors ShadowMapDepthPass. Nine source files import MetalSprocketsAddOns. Since #100, Blinn-Phong is in-repo, so these are the main remaining ties. Users must import MetalSprocketsAddOnsShaders just to make a light (the physics demo needed it). Want: MSSG-owned Light (a Swift type) and shadow map types, and drop the AddOns dependency where it is only used for these.

- `2026-10-15T20:10:26Z`: Audit: Light/its type enum and ShadowMap/ShadowContext/ShadowMapDepthPass are the only AddOns symbols MSSG uses. No MSSG shader includes AddOns headers, and no other dependency (PBR, glTF, SwiftMesh...) depends on AddOns. So after this: remove the AddOns package and both products from Package.swift, its imports from 9 source files and ~25 test files (mostly only for Light), and from the demos (they use only Light and ShadowContext).
- `2026-10-15T20:55:19Z`: MSSG no longer depends on MetalSprocketsAddOns. Added a Swift Light (same initializers and cases) and an internal SceneGraphShadowMap (the parts of AddOns' ShadowMap MSSG used, reversed depth only). ShadowContext.requiredColorUsage/requiredDepthUsage moved to SceneGraphShadows. Removed AddOns from both manifests, every import (45 files) and all Package.resolved files. Package tests, demo tests and goldens (including shadows) pass unchanged.

---

## 110: SceneKit Features demo does not show node opacity or fade actions

+++
status: closed
priority: medium
kind: task
labels: area:demo, effort:s
created: 2026-10-15T20:12:17Z
updated: 2026-10-15T20:31:01Z
closed: 2026-10-15T20:31:01Z
+++

Node.opacity and the fade actions (#76) have no demo. Add them to SceneKitFeaturesDemo: for example a "Fade" action that runs fadeOut then fadeIn on a shape, and an opacity slider on a parent node to show that children inherit it. Use Blinn-Phong or ShaderMaterial shapes; PBR ignores node opacity (#108).

- `2026-10-15T20:31:01Z`: SceneKitFeaturesDemo: shapes now sit under a "Shapes" group with a Shapes Opacity slider (inherited by every shape, including the ShaderMaterial capsule), and a Fade action runs fadeOut/fadeIn on the text. Test covers inheritance and the fade.

---

## 111: SceneKit Features demo does not show Blinn-Phong emission, normal maps or cull mode

+++
status: closed
priority: medium
kind: task
labels: area:demo, effort:s
created: 2026-10-15T20:12:17Z
updated: 2026-10-15T20:36:11Z
closed: 2026-10-15T20:36:11Z
+++

BlinnPhongSceneMaterial.emission, normalMap and cullMode (#83) have no demo. Add them to SceneKitFeaturesDemo: a glowing (emissive) shape, a shape with a procedural normal map (bumps or tiles, so no asset is needed), and a toggle that sets a shape's cullMode to .back or .front so the hidden side is visible. A normal map with a clear up direction would also check the +Y green convention, which no test covers.

- `2026-10-15T20:36:11Z`: SceneKitFeaturesDemo now has an emissive sphere, a box with a generated bump normal map (+Y up), and a sphere whose cull mode a Cull Mode choice sets. Tests check the materials, the choice, and that the generated map's green channel points up on the top of each bump. Goldens scenekit-features and scenekit-features-shadows re-recorded (only the three new objects differ). Not checked: whether the shader's +Y handling makes the bumps' upper sides brighter on screen; the goldens are too small to tell.

---

## 112: SceneKit Features demo has no orthographic camera

+++
status: closed
priority: medium
kind: task
labels: area:demo, effort:xs
created: 2026-10-15T20:12:17Z
updated: 2026-10-15T20:29:38Z
closed: 2026-10-15T20:29:38Z
+++

Orthographic cameras (#87) have no demo. Add a perspective/orthographic toggle to SceneKitFeaturesDemo that swaps the camera node's projection to OrthographicProjection (halfHeight sized to frame the scene). Check that SceneView's camera control and tap hit testing still work with it.

- `2026-10-15T20:29:38Z`: Added an Orthographic toggle to SceneKitFeaturesDemo that swaps the camera node's projection (halfHeight 4.5). Test: projection swaps both ways and a tap ray built like SceneView's hits the sphere. Not checked by hand: SceneView's camera control in orthographic mode (dolly moves the camera but does not zoom, since orthographic size does not depend on distance).

---

## 113: SceneKit Features demo does not use the node transform helpers

+++
status: closed
priority: low
kind: task
labels: area:demo, effort:s
created: 2026-10-15T20:12:17Z
updated: 2026-10-15T23:48:31Z
closed: 2026-10-15T23:48:31Z
+++

eulerAngles, worldPosition/worldOrientation setters, convertPosition/convertVector/convertTransform and look(at:) (#79) have no demo. Use them in SceneKitFeaturesDemo where they fit, for example a "Look at Ball" action that calls look(at:) once on a node (beside the existing lookAt constraint), and yaw/pitch/roll sliders bound to eulerAngles on one shape.

---

## 114: PBR materials have no render state (blend mode, depth, color mask, fill mode)

+++
status: closed
priority: low
kind: enhancement
labels: area:renderer, effort:m
created: 2026-10-15T20:21:37Z
updated: 2026-10-16T12:02:30Z
closed: 2026-10-16T12:02:30Z
+++

MaterialRenderState (#84) works for Blinn-Phong and ShaderMaterial. PBRSceneMaterial has none: PBRRenderer sets its own depth/stencil, blending and fill state inside MetalSprocketsPBR with no per-material hook (only alphaMode and doubleSided). Needs MetalSprocketsPBR to accept per-material blend mode, depth read/write, color write mask and fill mode (or a pipeline/encoder hook), then PBRSceneMaterial.renderState wired through.

- `2026-10-15T23:38:02Z`: Checked: PBRMaterialRenderer.makeElement builds one PBRRenderer for all entries; PBRRenderer (MetalSprocketsPBR) sets its own depth/blend/fill state inside, so wrapping it with materialRenderState from outside would be overridden. Punting: needs a MetalSprocketsPBR change first. Unblocker: OK to add per-material render state to MetalSprocketsPBR (e.g. PBRMaterial.renderState with blend mode, depth read/write, color write mask, fill mode, applied per batch in PBRRenderer) and push it? Then PBRSceneMaterial wires it through.
- `2026-10-16T01:59:20Z`: Blocked on MetalSprocketsPBR#15 (per-material render state).
- `2026-10-16T02:32:53Z`: Unblocked: upstream fix landed (dependencies updated).
- `2026-10-16T12:02:30Z`: PBRSceneMaterial.renderState exposes MetalSprocketsPBR's PBRRenderState: blend mode (opaque, alpha, premultiplied, additive), depth test and write, color write mask, and fill mode. It is stored on the shared PBRMaterial. Faded copies keep it. It is PBRRenderState, not MaterialRenderState: PBR has no subtract, multiply or screen blending. Test pbrRenderStateIsApplied did not compile before the change.

---

## 115: Keynote demo is missing slides for several features

+++
status: closed
priority: low
kind: task
labels: area:demo, effort:m
created: 2026-10-15T20:27:29Z
updated: 2026-10-16T01:55:15Z
closed: 2026-10-16T01:55:15Z
+++

The keynote demo (#98, KeynoteDemo.swift) has slides for the scene graph, shapes, materials, lights, actions, constraints, opacity/fades and blend modes. Features #98 listed with no slide yet: shadows, fog and environment, Transaction (used only for the camera flights), animation blending, morphing and skinning, glTF and Model I/O import, hit testing, SceneView, and physics. Lights are range-limited per slide; scene-wide settings (fog, shadows, environment) need a way to switch on per slide.

- `2026-10-16T00:03:20Z`: Added slides: Shadows, Fog, Implicit Animation (Transaction), Animation Blending, glTF & Model I/O (animated fox + pedestal), Hit Testing (click shapes to hop them), Physics (restacks on arrival), SceneView. Shadows/fog switch on per slide. Still missing: morphing and skinning.

---

## 116: Demos are listed twice: DemoCatalog.demos and SceneGraphDemos.all

+++
status: closed
priority: medium
kind: task
labels: area:demo, effort:s
created: 2026-10-15T21:07:57Z
updated: 2026-10-15T22:09:35Z
closed: 2026-10-15T22:09:35Z
+++

Each demo must be added in two places: DemoCatalog.demos (used by the CLI, DemoSnapshot and tests) and SceneGraphDemos.all in DemoKitDemos.swift (the app's picker), which also needs a hand-written DemoView wrapper type per demo. The keynote demo (#98) was added only to DemoCatalog and did not appear in the app. everyCatalogDemoIsInTheApp now catches a mismatch, but the duplication remains. Want one list: for example a single generic DemoView wrapper parameterised by catalog id, if DemoKit can take instances or a closure instead of one type per demo.

---

## 117: Candy demo gummies don't look subsurface-scattered

+++
status: closed
priority: low
kind: enhancement
labels: effort:s, area:demo
created: 2026-10-15T21:15:13Z
updated: 2026-10-23T13:22:41Z
closed: 2026-10-15T21:28:05Z
+++

The gummies in CandyDemo read as tinted plastic, not soft translucent candy. Light does not seem to bleed through thin edges or glow deeper in thick parts.

Current gummy material (CandyDemo.swift, gummy()): diffuse transmission 0.6, KHR_materials_volume with constant thicknessFactor 1 (no thickness texture), attenuation, volumeScatter with multiscatterColorFactor, sheen, clearcoat. No transmissionFactor.

Notes from MetalSprocketsGLTF / MetalSprocketsPBR:
- PBR.metal scales diffuse transmission color by attenuation using thicknessFactor × the thickness texture's green channel. The gummy has no thickness texture, so absorption is the same everywhere.
- KHRMaterialsVolumeScatter is only an approximation: there is no scattering pass. The multiscatter color tints diffuse transmission and halves it. multiscatterColorTexture and scatterAnisotropy are ignored.
- The GLTFViewer ShowcaseScene glass sample uses KHR_materials_transmission + ior + volume. The gummy uses none of that.

Expected: gummies look soft and translucent, with brighter, more saturated thin edges when backlit.

- `2026-10-15T21:28:05Z`: Gummies now use partial specular transmission (0.35, IOR 1.4), more diffuse transmission (0.9), lower roughness (0.4), shorter attenuation distance (0.5) and a stronger back light. Thickness still constant: no thickness texture, and view-dependent thinness at silhouettes is not something a texture can express. No test: visual tuning of a demo with no golden image; checked with scenegraph-demos --render candy.

---

## 118: Curved SceneGraph.Shape primitives render with faceted normals

+++
status: closed
priority: medium
kind: bug
labels: area:renderer
created: 2026-10-15T21:15:56Z
updated: 2026-10-23T13:22:41Z
closed: 2026-10-15T21:18:26Z
+++

Tori, capsules, spheres, cylinders and cones made from SceneGraph.Shape look faceted in the demos (e.g. SceneKitFeaturesDemo, KeynoteDemo, ShadowsDemo).

Shape.mesh() (Sources/MetalSprocketsSceneGraph/Shape.swift) calls the SwiftMesh generators without an attributes argument. SwiftMesh's default is MeshAttributes.default = [.flatNormals, .textureCoordinates], so every curved shape gets per-face normals.

CandyDemo avoids this by building its meshes directly with [.smoothNormals, .textureCoordinates].

The shapes also use SwiftMesh's default segment counts (torus 32x16, capsule 8 latitude segments), so silhouettes can still look polygonal.

Expected: curved shapes shade smoothly; box and plane stay flat.

---

## 119: No 2D text rendering

+++
status: closed
priority: medium
kind: feature
labels: effort:m, area:text
created: 2026-10-15T21:21:02Z
updated: 2026-11-12T19:37:39Z
closed: 2026-11-12T19:37:39Z
+++

SceneGraph can only show text as extruded 3D meshes (Shape.text, SwiftMesh extrusion). There is no flat, resolution-independent 2D text for labels, HUDs or slide copy.

MetalSprocketsAddOns has a Slug text renderer (Sources/MetalSprocketsAddOns/Slug: SlugFontAtlas, SlugTextMeshBuilder, SlugTextRenderPipeline) that renders glyph outlines on the GPU.

Want: 2D text in the scene graph using Slug from MetalSprocketsAddOns.

- `2026-11-07T17:19:23Z`: Possible starting point: the Slug text examples in MetalSprocketsExamples (Slug Debug, Text Panel, Spinning Sphere, Matrix Rain), MetalSprocketsExamples/Packages/MetalSprocketsExamples/Sources/MetalSprocketsExamples/Demos/Slug*Demo/.
- `2026-11-12T19:37:39Z`: Added SceneText and Node.text: flat text in the node's XY plane, drawn with MetalSprocketsAddOns Slug after the meshes, depth-tested, archived and cloned. Not covered: screen-space HUD text (use a node attached to the camera), node opacity, shadows, hit tests.

---

## 120: Keynote Materials slide: horizontal banding on spheres while animating

+++
status: closed
priority: medium
kind: bug
labels: area:renderer
created: 2026-10-15T21:22:03Z
updated: 2026-10-23T13:22:41Z
closed: 2026-10-16T01:58:26Z
+++

In KeynoteDemo, on the Materials slide during animation, the top row of red spheres shows horizontal stripes across their upper half. The stripes stop at a hard line near each sphere's equator. The bottom row of gold spheres looks fine.

Screenshot: /Users/schwa/Library/Application Support/CleanShot/media/media_uuSjrobEUn/Screenshot 2026-10-15 at 17.21.37@2x.png

Repro:
1. Run the demo app, open the Keynote demo.
2. Let it advance to the Materials slide.

Expected: smooth shading on all spheres.
Actual: striped, torn-looking upper hemispheres on the red spheres.

Unknown whether it is tied to the slide transition, the sphere mesh, or the material on that row.

- `2026-10-16T00:03:20Z`: Fixed in working copy: transparent (faded) Blinn-Phong meshes with cullMode .none blended back and front faces in index order, so back faces landed on top in bands. BlinnPhongBatchesElement now draws such meshes in two passes, back faces then front faces. Reproduced and verified with scenegraph-demos --render keynote --slide 3 at slide opacity 0.5.
- `2026-10-16T01:58:26Z`: Fixed

---

## 121: glTF loader ignores image-based light, transmission and variant names

+++
status: closed
priority: low
kind: enhancement
labels: area:assets, effort:m
created: 2026-10-15T22:00:46Z
updated: 2026-10-15T23:39:37Z
closed: 2026-10-15T23:39:37Z
+++

GLTFAsset.makeSceneGraph(device:) drops parts of the asset that MetalSprocketsGLTF already exposes:

- EXT_lights_image_based: GLTFAsset.environment() is public, but sceneGraph.environment is never set from it.
- Transmission: GLTFAsset.hasTransmission is true for glass assets, but the scene graph has no pass that renders the scene behind transmissive surfaces, so glass shows only the environment map.
- KHR_materials_variants: variantNames is not copied into GLTFSceneGraph, and a loaded scene graph cannot switch variants (needs MetalSprocketsGLTF to expose per-variant materials).

- `2026-10-15T23:39:37Z`: Done: the scene's EXT_lights_image_based light sets sceneGraph.environment.map; variantNames is on GLTFSceneGraph. Split off: transmission scene pass and runtime variant switching (new issues).

---

## 122: glTF material animation channels do not blend in AnimationMixer

+++
status: closed
priority: low
kind: enhancement
labels: area:animation, area:assets, effort:s
created: 2026-10-15T23:35:09Z
updated: 2026-10-16T06:42:29Z
closed: 2026-10-16T06:42:29Z
+++

KHR_animation_pointer material channels from GLTFSceneGraph use a Property whose get returns an empty array, because a material has no generic way to read back the animated value. AnimationMixer uses get as the rest value, so material channels cannot be weighted, cross-faded or added on top of other clips. They only work when a clip is applied directly (AnimationClip.apply / AnimationPlayer).

Expected: material channels blend like transform and light channels.
Actual: with a mixer, material channels are ignored when blending against the rest value.

- `2026-10-15T23:38:02Z`: Punting: MaterialProperty.factor in MetalSprocketsGLTF is set-only, so the scene graph cannot read a factor back for the mixer's rest value. Unblocker: OK to give .factor a getter (or key path) in MetalSprocketsGLTF and push?
- `2026-10-16T02:01:05Z`: Blocked on MetalSprocketsGLTF issue (material properties need a getter).
- `2026-10-16T02:01:08Z`: Upstream: MetalSprocketsGLTF#177.
- `2026-10-16T02:32:53Z`: Unblocked: upstream fix landed (dependencies updated).
- `2026-10-16T06:42:30Z`: gltfMaterial's get reads the animated state (MetalSprocketsGLTF AnimatedState.value(of:)), so the mixer has a rest value. Test: an additive layer at weight 0.5 fails before the fix and passes after.

---

## 123: Transmissive PBR materials do not show the scene behind them

+++
status: closed
priority: low
kind: enhancement
labels: area:renderer, effort:m
created: 2026-10-15T23:39:36Z
updated: 2026-10-16T02:06:09Z
closed: 2026-10-16T02:06:09Z
+++

PBR materials with transmissionFactor > 0 (glTF KHR_materials_transmission) refract only the environment map in the scene graph. MetalSprocketsPBR can sample a transmission scene (PBRRenderer.transmissionTarget, frame.hasTransmissionScene), but PBRMaterialRenderer never renders the opaque scene into one, so objects behind glass are not visible through it.

Expected: glass shows the refracted scene behind it.
Actual: glass shows only the environment map.

- `2026-10-16T02:06:10Z`: PBRMaterialRenderer adds a transmission pre-pass (new SceneGraphPrePassRenderer hook). Follow-ups: #129, #130.

---

## 124: Cannot switch glTF material variants on a loaded scene graph

+++
status: closed
priority: low
kind: enhancement
labels: area:assets, effort:s
created: 2026-10-15T23:39:37Z
updated: 2026-10-16T10:42:22Z
closed: 2026-10-16T10:42:22Z
+++

GLTFSceneGraph keeps variantNames, but the scene graph always shows the variant the GLTFAsset was loaded with. Switching means loading the asset again and rebuilding the graph, which loses node state and animation players.

Blocked on MetalSprocketsGLTF#176 (per-variant materials are not public).

- `2026-10-16T02:34:31Z`: Unblocked: upstream fix is in the resolved dependencies.
- `2026-10-16T10:42:22Z`: Added GLTFSceneGraph.selectVariant(_:): swaps each mesh node's materials using GLTFAsset.material(for:variant:), keeping node state, mesh and shadow flags. Test gltfMaterialVariantsSwitchInPlace did not compile before the change.

---

## 125: Constraints: no slider constraint and no isIncremental

+++
status: closed
priority: low
kind: feature
labels: area:scenegraph, effort:m
created: 2026-10-15T23:42:34Z
updated: 2026-10-16T00:05:43Z
closed: 2026-10-16T00:05:43Z
+++

SceneGraph.Constraint now has influenceFactor, isEnabled and an acceleration kind (#91), but still lacks:

- A slider constraint (SCNSliderConstraint): keeps a node from moving into physics bodies in a category, sliding along them. Needs a sphere-cast or overlap query from MetalSprocketsSceneGraphPhysics; the core module cannot see physics.
- isIncremental (SCNConstraint.isIncremental). Influence blends from the node's transform at the time the constraint runs, which carries the previous frame's result unless animation resets it. There is no switch for blending from the unconstrained transform instead.

- `2026-10-16T00:05:43Z`: Slider done: SceneGraphPhysicsWorld.sliderConstraint(radius:categoryBitMask:) (sphere sweep, stops and slides; uses node categoryBitMask). isIncremental left out on purpose: constraints write trs directly, so there is no unconstrained transform to blend from; supporting it would mean storing each node's pre-constraint transform every frame. Reopen if needed.

---

## 126: Keynote code panels: snippets would not compile as written

+++
status: closed
priority: low
kind: bug
labels: area:demo, effort:s
created: 2026-10-16T00:06:57Z
updated: 2026-11-07T15:55:52Z
closed: 2026-11-07T15:55:52Z
+++

The code panels in KeynoteDemo.swift show Swift that does not compile if pasted.

- Scene Graph and Shapes slides: Node(shape:material:) leaves out the required device: argument.
- Animation Blending slide: 'let controller' must be 'var' (blend and advance are mutating). 'mixer' is not defined.
- Actions slide: 'down' is not defined.

Expected: each snippet compiles, given the obvious names (materials, nodes) it refers to.

- `2026-11-07T15:55:53Z`: Fixed: Scene Graph and Shapes snippets pass device:; Actions defines down as up.reversed(); Animation Blending declares the mixer and makes the controller var; Materials uses BlinnPhongSceneMaterial's initializer instead of the demo-only .plastic helper. Verified by compiling all five snippets in a temporary test file (short type names via private typealiases, per #128), then removed. Materials and Animation Blending panels checked in offscreen renders.

---

## 127: Keynote code panels: snippets do not match what the slide does

+++
status: closed
priority: low
kind: bug
labels: area:demo, effort:s
created: 2026-10-16T00:06:57Z
updated: 2026-11-07T15:57:48Z
closed: 2026-11-07T15:57:48Z
+++

Some code panels in KeynoteDemo.swift differ from the code that builds the slide, or show demo-only API.

- Shadows slide: 'scene.shadows = SceneGraphShadows(...)' is a DemoScene property, not library API. Library users pass shadows to SceneView(..., shadows:).
- Scene Graph slide: the orbit's parent is shown as 'sun', but the demo parents it to the slide (the sun is a sibling).
- Actions slide: leaves out the rotate that runs in a group with the hop.

- `2026-11-07T15:57:48Z`: Fixed: Shadows panel shows the library API, SceneView(..., shadows:), and aims the light with trs.translation and look(at:) instead of the demo-only .camera(eye:target:) (which did not compile either); the Scene Graph demo now parents the orbit to the sun, as the panel shows; the Actions panel includes the spin grouped with the hop. The changed snippets were compiled in a temporary test file (removed); slides 1, 5 and 12 checked in offscreen renders.

---

## 128: Keynote code panels: decide on short type names

+++
status: closed
priority: low
kind: task
labels: area:demo, effort:s
created: 2026-10-16T00:06:57Z
updated: 2026-11-12T22:29:03Z
closed: 2026-11-12T22:29:03Z
+++

Keynote code panels use Node, Action, AnimationController and AnimationPlayer. The real names are SceneGraph.Node and so on, and there are no typealiases. Decide: keep short names for readability, use full names, or add public typealiases.

- `2026-11-12T22:29:03Z`: Decided: full names. Keynote code panels now use SceneGraph.Node, SceneGraph.Action, SceneGraph.Skin, SceneGraph.LevelOfDetail, SceneGraph.PostProcessing, SceneGraph.AnimationMixer/AnimationController/AnimationPlayer, so slide code compiles as written. No typealiases (Node/Action would pollute the global namespace).

---

## 129: Glass does not show non-PBR objects behind it

+++
status: closed
priority: low
kind: enhancement
labels: area:renderer, effort:m
created: 2026-10-16T02:06:06Z
updated: 2026-10-16T12:22:47Z
closed: 2026-10-16T12:22:47Z
+++

The transmission pre-pass (#123) draws only PBR entries. Blinn-Phong, ShaderMaterial and particle content behind transmissive PBR glass is missing from the refracted scene.

Expected: everything opaque behind glass shows through it.
Actual: only PBR meshes and the environment show through.

Needs the other material renderers to draw into the transmission target with linear (not tone-mapped) output.

- `2026-10-16T12:15:59Z`: Plan: (1) MetalSprocketsPBR#18 lets PBRTransmissionPass draw extra content. (2) The pre-pass hook gets the other renderers' opaque elements, in the main pass's batches. (3) PBRMaterialRenderer passes those elements to the transmission pass. Blinn-Phong already writes linear output. Particles are left out at first because they are transparent. Blocked on MetalSprocketsPBR#18.
- `2026-10-16T12:21:02Z`: Unblocked: MetalSprocketsPBR#18 landed.
- `2026-10-16T12:22:47Z`: PBRMaterialRenderer's transmission pre-pass now also draws the other renderers' opaque batches (new otherOpaqueContent argument on SceneGraphPrePassRenderer, using MetalSprocketsPBR#18's additionalContent). Blinn-Phong shows through glass. ShaderMaterial does too if its shaders output linear color. Particles are still left out (transparent). Test glassShowsBlinnPhongBehindIt fails before the change.

---

## 130: Transmission pre-pass ignores fades and light category masks

+++
status: closed
priority: low
kind: bug
labels: area:renderer, effort:s
created: 2026-10-16T02:06:06Z
updated: 2026-10-16T02:42:08Z
closed: 2026-10-16T02:42:08Z
+++

PBRMaterialRenderer's transmission pre-pass (#123) draws all PBR entries as one model with all lights. In the scene seen through glass, fading nodes are drawn fully opaque, and lights light nodes their category masks exclude.

Expected: the scene behind glass matches the main pass.

Blocked on MetalSprocketsPBR#16 (PBRTransmissionPass from existing renderers).

- `2026-10-16T02:32:54Z`: Unblocked: upstream fix landed (dependencies updated).
- `2026-10-16T02:42:08Z`: The transmission pre-pass now uses the main pass's batches (renderBatches, now public): per-batch lights and material overrides through PBRTransmissionPass(renderers:). The light-mask test fails before the fix. Fades already looked right before the change (5% red behind glass was dim either way), so there is no fade test.

---

## 131: Add SceneKit-style debug statistics overlay

+++
status: closed
priority: medium
kind: feature
labels: effort:l, area:renderer
milestone: Rendering
created: 2026-10-16T02:37:54Z
updated: 2026-11-20T06:32:25Z
closed: 2026-11-20T06:10:38Z
+++

Add an optional debug info overlay to the scene view, like SceneKit's showsStatistics.

Reference: https://p.kagi.com/proxy/FG7aA.png?c=paVMepdr69omyIsuiCcXRC3n_YTvrIv4uKvP_RH_p1sKrZU_OYHNk4M0KKz7GNsN

Collapsed bar shows:
- Backend and FPS (e.g. 'Metal 60fps')
- Draw call count
- Triangle/vertex count
- Frame-time sparkline

Expanded panel shows:
- Donut chart of frame time (e.g. 0.2 s)
- Breakdown by phase with color legend: e.g. update/animation, scene graph traversal, culling, encoding/rendering, GPU time, 2D/UI overlay

Done when: a view modifier or flag turns the overlay on, and it shows live per-frame stats.

- `2026-11-20T06:10:38Z`: Statistics overlay (.sceneStatistics / SS_SHOWS_STATISTICS) now shows Metal FPS, meshes, triangles, vertices, lights and a frame-time sparkline; tap to expand a donut chart of frame time by phase (scene update, element update, setup, encoding, GPU). Mesh count stands in for draw calls; no separate 2D/UI phase is measured.

---

## 132: No built-in debug visualization modes for scene graph rendering

+++
status: closed
priority: medium
kind: feature
labels: effort:l, area:renderer
created: 2026-10-17T12:19:22Z
updated: 2026-10-24T15:04:55Z
closed: 2026-10-24T15:04:55Z
+++

SceneGraph has no standard way to view a scene in debug modes such as normals, UVs, tangents, world position or material channels. The only option is ShaderMaterial.normals(), which has to be set on each node by hand.

Related debug shaders already exist in sibling packages:
- MetalSprocketsAddOns: DebugRenderPipeline / DebugShaders.metal (DebugShadersMode: normals, texture coordinates, tangents, bitangents, world and local position, IDs).
- MetalSprocketsPBR: PBRRenderer.debugView (PBRDebugView: base color, alpha, metallic, roughness, occlusion, emissive, shading and geometric normals, tangents, UVs, UV checker, front facing, transmission, clearcoat, sheen, iridescence and more). The GLTF viewer uses it.

None of these can be turned on for a whole SceneGraph or SceneView, and Blinn-Phong has no equivalent.

Requested (per user): make debug shaders a default part of this project, so any scene can be shown in a debug mode.

- `2026-10-24T14:17:41Z`: Related: #188 (Composer debug shapes for lights and cameras).
- `2026-10-24T14:18:20Z`: Related: #188 (Composer debug shapes for lights and cameras).

---

## 133: MeshEntry values are copied many times per frame

+++
status: closed
priority: medium
kind: bug
created: 2026-10-17T12:35:33Z
updated: 2026-10-17T12:51:38Z
closed: 2026-10-17T12:51:38Z
+++

SceneGraph.MeshEntry is a large struct: a Node reference, a world transform, a MetalMesh (a struct holding arrays and dictionaries of Metal buffers), a material existential and a few flags. Each frame the render path copies every entry several times: meshEntries(), the category-mask filter, applyLevelsOfDetail, renderBatches, partitionMeshEntries, and the renderer's own intermediate arrays (for example BlinnPhongMaterialRenderer's item tuples and InstanceBatch). Every copy retains and releases each reference inside the entry.

Measured on the keynote's Performance slide (1,600 crates, Release build, after the Blinn-Phong sorting and batch-key fixes): about 4.1 ms per frame, of which roughly 15% (458 of 2,654 main-thread samples) is 'outlined init with copy' or 'outlined destroy' of SceneGraph.MeshEntry and MetalMesh.

---

## 134: Renderers rebuild draw batches every frame even when only transforms change

+++
status: closed
priority: medium
kind: feature
created: 2026-10-17T12:35:33Z
updated: 2026-10-17T12:51:38Z
closed: 2026-10-17T12:51:38Z
+++

BlinnPhongMaterialRenderer.makeElement regroups all entries by pipeline key, builds an instance-batch key per entry and hashes it, every frame. When a scene's structure (meshes, materials, visibility, opacity) is unchanged and only node transforms move, the grouping comes out the same each frame; only the model matrices differ.

On the keynote's Performance slide (1,600 animated crates, 3 batches) this grouping work is repeated 1,600 times per frame. The scene graph has one revision counter, so a renderer cannot tell a transform-only change from a structural one.

---

## 135: No explicit instancing API; drawing many copies always goes through per-node implicit instancing

+++
status: closed
priority: medium
kind: feature
labels: effort:l, area:scenegraph
milestone: Performance-2
created: 2026-10-17T12:50:07Z
updated: 2026-11-22T15:31:11Z
closed: 2026-11-22T15:31:11Z
+++

The only way to draw many copies of a mesh is one Node per copy. Renderers then discover the repeats each frame (implicit instancing): flatten the tree into one MeshEntry per node, cull each entry, and group entries back into instance batches. Even with the cached batching from #134, the per-node cost remains: node traversal and world transforms, one MeshEntry and one frustum test per copy, and gathering one model matrix per copy every frame.

On the keynote's Performance slide this scales with crate count: 1,600 crates took about 1.6 ms per frame and 484 crates about 0.9 ms (Release, offscreen benchmark), almost all on the CPU, for what the GPU draws as 3 instanced calls.

There is no way to give the scene graph a single node holding a mesh, a material and an array of instance transforms (and optionally per-instance colors), like SCNGeometry with a custom instance buffer or EXT_mesh_gpu_instancing, so that the cost does not grow with one node per copy. glTF EXT_mesh_gpu_instancing is currently expanded into child nodes for the same reason.

- `2026-11-12T20:08:30Z`: Autonomous run: punted. Looked at adding per-node instance transforms carried on MeshEntry. It touches 16 files (every renderer, PBR's per-node poses, shadows, culling, bounds, LOD, hit testing, deformation, selection outline, archive, glTF EXT_mesh_gpu_instancing import), and several design choices have no answer in the repo yet. Unblocker: answer the design question on this issue.
- `2026-11-12T20:08:30Z`: Question 1 (design): Shape of explicit instancing: (a) Node field 'instances: [float4x4]' (+ optional per-instance colors) on a mesh node, carried on one MeshEntry, with renderers that cannot draw instances getting an expanded fallback; or (b) a separate content case like .instancedMesh(mesh, material, transforms)? And: should hit tests report an instance index, should shadows/LOD/culling treat instances individually or as one bounds, and must PBR support it in the first cut?
- `2026-11-16T21:28:02Z`: Answer 1: b, unsure about othe rquestions - lets go with default answers and improve later
- `2026-11-22T15:31:11Z`: Node.Content.instancedMesh: one node, many copies, expanded into per-copy mesh entries so all renderers, culling, shadows, LOD and hit testing work (Hit/MeshEntry.instanceIndex). Archived; shapes supported. Remaining per-copy frame cost, glTF EXT_mesh_gpu_instancing import, physics and per-instance colors: #604.

---

## 136: Ambient occlusion is part of PostProcessing and darkens the final lit color

+++
status: closed
priority: medium
kind: bug
labels: effort:m, area:renderer
milestone: Correctness
created: 2026-10-17T13:09:48Z
updated: 2026-11-20T06:32:00Z
closed: 2026-11-16T21:50:05Z
+++

Screen-space ambient occlusion is configured as SceneGraph.PostProcessing.ambientOcclusion, next to exposure, contrast, saturation and vignette, and runs as a post pass (ambient_occlusion in PostProcessing.metal) that multiplies the final rendered color.

Problems:
- It is grouped with color grading, although it is a lighting effect.
- It darkens all light at a pixel: direct lighting, specular highlights and emission are occluded, not just ambient and indirect light. A crease lit by a spotlight still goes dark, and emissive or unlit content (for example the keynote's code panels and titles) is darkened.
- Material renderers never see the occlusion: Blinn-Phong ambient and PBR image-based lighting cannot apply it to their ambient terms.

Expected: ambient occlusion reduces only ambient and indirect lighting, and is configured as a lighting setting, separate from post-processing color adjustments.

\- `2026-11-07T15:50:56Z`: Autonomous run: scoped, not changed. Doing this needs (1) the AO texture computed before the material passes (a depth prepass, or reordering so AO runs between a depth-only pass and shading), (2) Blinn-Phong to multiply only its ambient term by it, (3) PBR to multiply only its IBL/indirect term by it; MetalSprocketsPBR has no screen-space occlusion input today, so that is a change in MetalSprocketsPBR, and (4) a public API move of PostProcessing.ambientOcclusion to a lighting setting (for example SceneGraph.ambientOcclusion or Environment.ambientOcclusion). Punting: it is a cross-package design change, and the API placement is your call. Questions: where should the setting live, and is a depth prepass for AO acceptable (it costs a second geometry pass when AO is on)?
\- `2026-11-07T16:59:55Z`: Question 1 (design): Where should the ambient occlusion setting live (for example SceneGraph.ambientOcclusion or Environment.ambientOcclusion), and is a depth prepass acceptable when AO is on?
\- `2026-11-12T02:06:16Z`: Answer 1: do not care
\- `2026-11-12T03:34:31Z`: Auto-fixer run: punted on an upstream dependency. Per 136-Q1 ('do not care') the plan is: the setting moves from PostProcessing to SceneGraph.Environment.ambientOcclusion; with AO on, a depth prepass feeds an SSAO pass before shading; Blinn-Phong multiplies only its ambient term and PBR only its indirect/IBL terms. MetalSprocketsPBR has no screen-space occlusion input (only the material occlusion texture), filed as MetalSprocketsPBR #24. Doing Blinn-Phong alone would leave PBR scenes on the old post-process path, so the whole change waits for #24.
\- `2026-11-16T21:30:14Z`: Unblocked by decision: do **not** wait for MetalSprocketsPBR #24. Land the Blinn-Phong path first and accept that PBR scenes temporarily stay on the old post-process AO path.

Scope for this issue:
1. Move the setting from `SceneGraph.PostProcessing.ambientOcclusion` to `SceneGraph.Environment.ambientOcclusion`.
2. With AO enabled, run a depth prepass feeding an SSAO pass before shading (accepted cost: a second geometry pass when AO is on).
3. Blinn-Phong multiplies **only** its ambient term by the occlusion factor.
4. PBR: unchanged for now — still the final-color post pass — until MetalSprocketsPBR gains a screen-space occlusion input (MetalSprocketsPBR #24). Note the inconsistency in release notes/docs so PBR scenes are not assumed fixed.

- `2026-11-16T21:30:43Z`: Follow-up for the PBR half filed as #408 (blocked on this issue and on MetalSprocketsPBR #24). Closing this one should not be read as "AO is fixed for PBR scenes".

---

## 137: Evaluate MetalSprocketsParticles as replacement for particle system

+++
status: closed
priority: medium
kind: task
labels: has-subtasks, effort:xl, area:renderer
depends: 138, 139, 140, 141, 142, 143
created: 2026-10-19T12:06:26Z
updated: 2026-10-21T17:34:49Z
closed: 2026-10-21T17:34:49Z
+++

Evaluate MetalSprocketsParticles (https://github.com/schwa/MetalSprocketsParticles, local: /Users/schwa/Projects/Scratch/MetalSprocketsParticles) as a replacement for the current particle system. If adopted, it becomes our particle system and the in-repo MetalSprocketsParticles target is deleted.

## Prelim findings (code read only, not built or benchmarked)

No show stoppers found.

Current system: small CPU sim (MetalSprocketsParticles target, ParticleRenderer.swift, Particles.metal). Sorts on CPU and builds a new MTLBuffer every frame. Used by KeynoteDemo, ParticleTests, ParticleSystemTests.

Candidate: about 8.6k lines, GPU sim and render, built as MetalSprockets elements (runtime.simulate / runtime.render). Render-pass agnostic.

### Integration work
- Delete our MetalSprocketsParticles target (same product and type names).
- Model split: ParticleSystem (Codable description) vs ParticleSystemRuntime (GPU state). Node.particleSystems must hold runtimes or a wrapper. Rethink clone() sharing.
- Move per-frame simulate out of SceneView.advanceParticles into the renderer frame setup. Pass node world transforms via simulate(transforms:).
- Hidden nodes: map to the per-emitter isEmitting.
- Port KeynoteDemo effects (fire, fountain, firefly trail) and the tests.
- Check extra dependencies: SwiftMesh, MetalCompilerPlugin.

### Upstream changes needed
- Reversed depth: they use .less; we use .greater. Need an option or a caller-supplied depth compare.
- Soft particles need a scene depth texture from our renderer (optional; depends on MetalSprockets #530).
- cameraEye/cameraTarget on ParticleSystem are irrelevant to us (cosmetic).

- `2026-10-20T02:25:07Z`: Split into subtasks: #138 → #139 → #140 → #141 → #142, #143
- `2026-10-21T17:34:49Z`: Adopted. All subtasks done.

---

## 138: Upstream: configurable depth compare in MetalSprocketsParticles

+++
status: closed
priority: medium
kind: task
labels: effort:m, subtask, area:renderer
created: 2026-10-20T02:25:07Z
updated: 2026-10-21T16:47:49Z
closed: 2026-10-21T16:47:49Z
+++

MetalSprocketsParticles uses .less depth compare; we use reversed-Z (.greater). Add an option or caller-supplied depth compare upstream. Done when particles depth-test correctly against a .greater depth buffer. Part of #137.

- `2026-10-21T16:47:49Z`: Already done upstream: ParticleSystemRuntime.reverseZ (#144) gives .greater depth compare. Package tagged 0.0.1 on GitHub.

---

## 139: Adopt MetalSprocketsParticles package and delete in-repo particle target

+++
status: closed
priority: medium
kind: task
labels: effort:m, subtask, area:renderer
depends: 138
created: 2026-10-20T02:25:07Z
updated: 2026-10-21T17:09:58Z
closed: 2026-10-21T17:09:58Z
+++

Add the MetalSprocketsParticles package dependency (check SwiftMesh and MetalCompilerPlugin deps). Delete the in-repo MetalSprocketsParticles target, ParticleRenderer.swift, and Particles.metal. Done when the package builds. Part of #137.

- `2026-10-21T17:09:58Z`: Done: MetalSprocketsParticles (GitHub, branch main) adopted; SceneParticleSystem wraps description + runtime; simulate/render in SceneGraphElement.

---

## 140: Integrate ParticleSystem/ParticleSystemRuntime into Node model

+++
status: closed
priority: medium
kind: task
labels: effort:m, subtask, area:renderer
depends: 139
created: 2026-10-20T02:25:07Z
updated: 2026-10-21T17:09:59Z
closed: 2026-10-21T17:09:59Z
+++

Node.particleSystems holds runtimes or a wrapper. Split Codable description from GPU runtime state. Rethink clone() sharing. Map hidden nodes to per-emitter isEmitting. Part of #137.

- `2026-10-21T17:09:59Z`: Done: MetalSprocketsParticles (GitHub, branch main) adopted; SceneParticleSystem wraps description + runtime; simulate/render in SceneGraphElement.

---

## 141: Move particle simulation into renderer frame setup

+++
status: closed
priority: medium
kind: task
labels: effort:m, subtask, area:renderer
depends: 140
created: 2026-10-20T02:25:07Z
updated: 2026-10-21T17:09:59Z
closed: 2026-10-21T17:09:59Z
+++

Move per-frame simulate out of SceneView.advanceParticles into renderer frame setup. Pass node world transforms via simulate(transforms:). Done when particles simulate and render in the scene. Part of #137.

- `2026-10-21T17:09:59Z`: Done: MetalSprocketsParticles (GitHub, branch main) adopted; SceneParticleSystem wraps description + runtime; simulate/render in SceneGraphElement.

---

## 142: Port KeynoteDemo particle effects to new system

+++
status: closed
priority: medium
kind: task
labels: effort:m, subtask, area:renderer
depends: 141
created: 2026-10-20T02:25:07Z
updated: 2026-10-21T17:34:48Z
closed: 2026-10-21T17:34:48Z
+++

Port fire, fountain, and firefly trail effects in KeynoteDemo. Done when they look and behave as before. Part of #137.

- `2026-10-21T17:34:48Z`: Fire, fountain and firefly trail ported; keynote-particles golden added.

---

## 143: Port particle tests to new system

+++
status: closed
priority: medium
kind: task
labels: effort:m, subtask, area:renderer
depends: 141
created: 2026-10-20T02:25:07Z
updated: 2026-10-21T17:34:48Z
closed: 2026-10-21T17:34:48Z
+++

Port ParticleTests and ParticleSystemTests to the new particle system. Done when tests pass. Part of #137.

- `2026-10-21T17:34:48Z`: ParticleTests ported (draw/depth, follows node, hidden stops emitting); old ParticleSystemTests removed with the target.

---

## 144: Particle effect colliders ignore the node transform

+++
status: closed
priority: low
kind: bug
created: 2026-10-21T17:34:49Z
updated: 2026-10-21T17:53:15Z
closed: 2026-10-21T17:53:15Z
+++

SceneParticleSystem passes system.colliders(at:) as is, so an effect's colliders stay in world space while its emitters follow the node. Transform them by the node's world transform. Follow-up to #137.

- `2026-10-21T17:53:15Z`: Collider.transformed(by:) applies the node's world transform each step.

---

## 145: Soft particles: pass scene depth to particle render

+++
status: closed
priority: low
kind: feature
created: 2026-10-21T17:34:49Z
updated: 2026-10-21T17:53:15Z
closed: 2026-10-21T17:53:15Z
+++

SceneGraphElement calls runtime.render(projection:view:) without sceneDepth, so emitters with softness do not fade into geometry. Needs a scene depth texture that is not the pass's depth attachment. Follow-up to #137.

- `2026-10-21T17:53:15Z`: Scene depth copied to r32Float after the scene pass; soft particles draw in a second pass with render(sceneDepth:).

---

## 146: Upstream MetalSprocketsParticles: sprite depth state and multi-step frames

+++
status: closed
priority: low
kind: task
created: 2026-10-21T17:34:49Z
updated: 2026-10-21T17:53:15Z
closed: 2026-10-21T17:53:15Z
+++

1. Sprite draws set no depth state and inherit the enclosing pass's (ours writes depth), which cut dark squares into additive effects. We override with .depthCompare(function: .greater, writes: false); upstream should set it itself. 2. More than ~4 simulate calls in one frame gave nondeterministic results (alive-count readback ring). We step once per frame; upstream should support or document it. Follow-up to #137.

- `2026-10-21T17:53:15Z`: Workarounds in place here; upstream tracked as MetalSprocketsParticles #236 and #237.

---

## 147: Pin MetalSprocketsParticles by version

+++
status: closed
priority: low
kind: task
created: 2026-10-21T17:34:49Z
updated: 2026-10-23T13:00:15Z
closed: 2026-10-23T13:00:15Z
+++

Package.swift and the demo package use branch main because the 0.0.1 tag depends on MetalSprockets main (#530). Switch both to .upToNextMinor once MetalSprockets is released with #530 and Particles is re-tagged.

---

## 148: Dice demo: bevel die edges

+++
status: closed
priority: low
kind: enhancement
labels: area:demo, effort:s
created: 2026-10-22T01:05:11Z
updated: 2026-11-07T16:14:53Z
closed: 2026-11-07T16:14:53Z
+++

DiceGeometry builds dice with sharp edges. Real dice (and the old Dice by PCalc models) have rounded edges, which catch highlights and read as solid objects, especially on the metal and glass styles. Bevel or chamfer each edge in DiceGeometry, keeping per-face texture coordinates and the convex hull used for physics. Done when the dice show rounded edges in the Dice demo and the numbers still sit on their faces.

- `2026-11-07T16:14:53Z`: Fixed: DiceGeometry insets each face by 5% of the circumradius and closes the gaps with a strip along each edge and a polygon at each corner. Each bevel vertex keeps its face's normal, so the normal turns smoothly across the bevel and the edges catch highlights like rounded ones. Faces keep their own atlas mapping (numbers unchanged); bevels sample a blank atlas corner. The physics convex hull comes from the mesh, so it follows the bevel. Checked in a lined-up Dice render (--value "Line Up=1"); diceHaveBeveledEdgesAndCorners tests F+E+V polygons for every kind and that the bevel stays inside the solid.

---

## 149: Dice demo: use real-world face numbering

+++
status: closed
priority: low
kind: enhancement
labels: area:demo, effort:xs
created: 2026-10-22T01:05:11Z
updated: 2026-11-07T16:08:32Z
closed: 2026-11-07T16:08:32Z
+++

DiceGeometry numbers faces with a simple scheme: opposite faces add up to n + 1 (n - 1 for the D10, numbered 0 to 9), but the arrangement around each corner is arbitrary. Store-bought dice follow conventions (for example, a D6 with 1, 2, 3 meeting counterclockwise at a corner; a balanced D20). Done when each die kind matches a standard layout.

- `2026-11-07T16:08:32Z`: Fixed: D6 now follows the Western layout (1, 2, 3 counterclockwise at a corner, seen from outside; swapping 3 and 4 when the generic numbering came out mirrored), and the D10 has its odd numbers around one tip and even numbers around the other (opposite faces add to 9). D8, D12 and D20 keep the standard opposite-sum rule (9, 13, 21); D4 shows vertex numbers as before. Not done: a 'balanced' D20 layout (several competing schemes); the D20 uses the common opposite-sum-21 convention. Tests: DiceNumberingTests (D6 chirality and D10 halves failed before; opposite sums for every kind).

---

## 150: Rename MetalSprocketsSceneGraph to SceneSprocket

+++
status: closed
priority: medium
kind: task
created: 2026-10-22T01:29:01Z
updated: 2026-10-22T15:07:06Z
closed: 2026-10-22T15:07:06Z
+++

Rename the package and its products to SceneSprocket. Scope to decide: package name, library/module names (MetalSprocketsSceneGraph, MetalSprocketsSceneGraphPBR, ...BlinnPhong, ...ShaderMaterial, ...Physics, ...Shaders), the demo package and app, the repository, documentation, and dependents (MetalSprocketsParticles demos, others that import these modules).

- `2026-10-22T15:07:06Z`: Renamed: package SceneSprocket; modules SceneSprocket, SceneSprocketPBR, SceneSprocketBlinnPhong, SceneSprocketShaderMaterial, SceneSprocketPhysics, SceneSprocketShaders, SceneSprocketAudio; demo package SceneSprocketDemos, app SceneSprocketDemo (bundle id io.schwa.SceneSprocketDemo), CLI scenesprocket-demos. Swift type names unchanged. Left for the owner: rename the repo folder (then change package: "MetalSprocketsSceneGraph" to "SceneSprocket" in Demo/Packages/SceneSprocketDemos/Package.swift and container in .xcb.toml), the GitHub repository, and references in other repos (MetalSprocketsParticles Methodology.md, MetalSprocketsGLTF PublicMaterialPointerTests.swift, other repos' ISSUES.md).

---

## 151: Demos for every supported feature

+++
status: closed
priority: medium
kind: task
created: 2026-10-22T01:40:08Z
updated: 2026-10-22T14:05:29Z
closed: 2026-10-22T14:05:29Z
+++

Every feature should have a demo: a standalone demo, a keynote slide, or a clearly labeled part of a larger demo (Dice, Gears, Shadows, SceneKit Features). glTF loading and particles are out of scope here.

Check an item when a demo shows it. Items marked "(keynote)" are partly shown on a keynote slide today, so check whether that is enough or needs its own demo.

## Scene graph and nodes
- [ ] Node hierarchy: add, insert, remove, replace children (keynote: Scene Graph)
- [ ] Transforms: TRS and matrix local transforms, pivot
- [ ] Node space: worldTransform, worldPosition, worldOrientation, eulerAngles, convertPosition/Vector/Transform, look(at:)
- [ ] Visibility (isVisible) and node opacity (keynote: Opacity & Fades)
- [ ] Rendering order
- [ ] Category bit masks: camera, light (lightCategoryBitMask) and hit-test masks (SceneKit Features)
- [ ] Clone and flattenedClone
- [ ] Bounds: meshBounds, subtreeBounds, worldBounds
- [ ] Statistics (node, mesh, triangle, light, camera counts)
- [ ] Revision and change tracking

## Geometry
- [ ] Shapes: box, sphere, plane, cylinder, cone, capsule, torus (keynote: Shapes)
- [ ] Extruded text (keynote: Shapes)
- [ ] Custom meshes (SwiftMesh): generated dice, gears (Dice, Gears)
- [ ] Multiple materials per mesh (submeshes)
- [ ] Subdivision (subdivisionLevel)
- [ ] Levels of detail
- [ ] Instancing: identical mesh + material batched (keynote: Performance)
- [ ] Frustum culling (keynote: Performance)

## Cameras
- [ ] Perspective camera
- [ ] Orthographic camera
- [ ] Camera nodes and switching the point of view
- [ ] Camera category bit mask

## Lights
- [ ] Directional light
- [ ] Point light with range
- [ ] Spot light (inner and outer cone)
- [ ] Light color and intensity
- [ ] Light category masks (lights that affect only some nodes)
- [ ] Default lighting (SceneView autoenablesDefaultLighting)

## Shadows
- [ ] Directional, spot and point light shadows (Shadows demo)
- [ ] Intensity, color, softness (Shadows demo)
- [ ] Resolution, depth bias, slope scale
- [ ] castsShadow / receivesShadow per mesh (Shadows demo: floor)
- [ ] Shadows sampled in shader (Blinn-Phong, PBR) and screen-space shadow mask (other materials)

## Blinn-Phong materials
- [ ] Ambient, diffuse, specular, shininess
- [ ] Color and texture sources, texture tint
- [ ] Emission
- [ ] Normal map
- [ ] Opacity and diffuse texture alpha
- [ ] Cull mode (front, back, none)

## PBR materials (MetalSprocketsPBR)
- [ ] Base color, metallic, roughness (factors and textures) (keynote: Materials; Dice)
- [ ] Normal map with normal scale (Dice)
- [ ] Occlusion map and strength
- [ ] Emissive color, texture and strength (Dice: Glow)
- [ ] Alpha modes: opaque, mask (cutoff), blend
- [ ] Unlit
- [ ] Texture transforms (offset, rotation, scale, texCoord set)
- [ ] Transmission, thickness, attenuation, IOR (keynote: Glass; Dice: Ruby Glass)
- [ ] Dispersion (Dice: Rainbow Crystal)
- [ ] Specular and specular color
- [ ] Iridescence (keynote: PBR Extensions; Dice: Pearl)
- [ ] Anisotropy (Dice: Brushed Steel)
- [ ] Sheen (keynote: PBR Extensions; Dice: Velvet)
- [ ] Clearcoat, clearcoat roughness, clearcoat normal (keynote: PBR Extensions; Dice)
- [ ] Diffuse transmission (keynote: PBR Extensions; Dice: Gummy)
- [ ] Volume scatter and multiscatter color (Dice: Gummy)
- [ ] Retroreflection
- [ ] Specular-glossiness workflow
- [ ] Environment maps: studio, uniform color, equirectangular image; intensity; exposure
- [ ] Environment background with blur, and environment rotation
- [ ] Double-sided materials

## Shader materials
- [ ] Custom vertex and fragment shaders with parameters (float, vectors, matrix, texture, sampler, buffer) (keynote: Custom Shaders)
- [ ] Built-in normals and rim materials

## Render state (all material families)
- [ ] Blend modes: alpha, add, subtract, multiply, screen, replace (keynote: Blend Modes)
- [ ] Depth write and depth test on/off
- [ ] Color write mask
- [ ] Wireframe fill mode
- [ ] Transparency sorting and node opacity

## Environment and post-processing
- [ ] Background: none, color, environment
- [ ] Fog: color, start/end distance, density exponent (keynote: Fog)
- [ ] Exposure, contrast, saturation (keynote: Post-processing)
- [ ] Vignette (Shadows demo)
- [ ] Screen-space ambient occlusion (Shadows demo)

## Actions
- [ ] move by / to
- [ ] rotate by / to (axis-angle, Euler, quaternion)
- [ ] scale by / to
- [ ] fade in / out / opacity to / by (keynote: Opacity & Fades)
- [ ] wait, wait with range
- [ ] custom, run, hide, unhide, removeFromParent
- [ ] sequence, group, repeat, repeatForever (keynote: Actions)
- [ ] Timing modes: linear, ease in, ease out, ease in-out, custom
- [ ] Action keys, removal, hasAction, node actionSpeed

## Implicit animation
- [ ] Transaction.animate and withoutAnimation (keynote: Implicit Animation)

## Animation clips
- [ ] Keyframed translation, rotation, scale channels
- [ ] Morph weight channels
- [ ] Custom property channels (light color, visibility, light range, cone angles, camera field of view)
- [ ] Interpolation modes
- [ ] Animation events
- [ ] AnimationPlayer: speed, looping, repeat count, autoreverse, timing mode
- [ ] Blending: AnimationMixer, AnimationController, layers (override / additive), blend weights (keynote: Animation Blending)
- [ ] Root motion
- [ ] Animation state machine: states, transitions with fades and conditions

## Constraints
- [ ] lookAt (keynote: Constraints)
- [ ] billboard (all axes and limited axes)
- [ ] replicator (position, orientation, scale, offsets)
- [ ] avoidOccluder
- [ ] distance (minimum, maximum)
- [ ] inverseKinematics
- [ ] acceleration
- [ ] transform (custom closure)
- [ ] slider constraint (physics module)

## Deformation
- [ ] Morph targets with weights, by name (keynote: Deformation)
- [ ] Skinning: skins, joints, inverse bind matrices (keynote: Deformation; fox)

## Hit testing and queries
- [ ] Ray and segment hit tests with options (category mask, back-face culling, bounding box only, first only, maximum distance, root node) (keynote: Hit Testing)
- [ ] Hit details: position, normal, texture coordinates, barycentric, triangle
- [ ] Project and unproject points
- [ ] Nodes inside the frustum

## Physics (MetalSprocketsSceneGraphPhysics, Jolt)
- [ ] Static, dynamic, kinematic bodies (keynote: Physics; Dice)
- [ ] Shapes: box, sphere, capsule, cylinder, bounding box, convex hull, mesh (Dice: convex hull)
- [ ] Mass, friction, restitution
- [ ] Velocity, angular velocity, impulses (Dice)
- [ ] Gravity

## Audio
- [ ] Audio players on nodes, positional audio, SceneView audio

## SceneView (SwiftUI)
- [ ] allowsCameraControl, autoenablesDefaultLighting, showsStatistics (keynote: SceneView)
- [ ] Delegate callbacks (update, after actions, after constraints)
- [ ] Tap handling with hit-test category mask
- [ ] External camera binding

- `2026-10-22T14:05:29Z`: Superseded by Documentation/Features.md.

---

## 152: Feature gaps vs. SceneKit, RealityKit, three.js and others

+++
status: closed
priority: low
kind: task
created: 2026-10-22T01:42:26Z
updated: 2026-10-22T14:05:30Z
closed: 2026-10-22T14:05:30Z
+++

Features in SceneKit, RealityKit, three.js, Babylon.js, Godot and Filament that MetalSprocketsSceneGraph does not have. Compiled from what those libraries document plus Documentation/SceneKitComparison.md; not a commitment to build all of it. Glance at each item and either file its own issue, link the existing one, or strike it.

Already tracked elsewhere: HDR, tone mapping, bloom, depth of field (#45); save/load (#52); USD/USDZ loading (#31); shape options (#80); tube, pyramid, floor, Bézier extrusion (#81); ambient node, temperature, IES and area lights (#86); shadow cascades and per-light settings (#88); explicit instancing (#135).

## Rendering
- [ ] Screen-space reflections (SceneKit, Babylon, Godot)
- [ ] Planar reflections / mirror surfaces; reflective floor (SceneKit SCNFloor, three.js Reflector)
- [ ] Reflection probes / local environment probes (RealityKit, Godot, Unity-style)
- [ ] Image-based lighting from a scene capture (render the scene into a cube map)
- [ ] Skybox / procedural sky (three.js Sky, Godot, Babylon)
- [ ] Motion blur, chromatic aberration, film grain, lens flares (SceneKit, Babylon, Godot)
- [ ] Anti-aliasing options: MSAA settings, FXAA/SMAA/TAA (three.js, Babylon, Godot)
- [ ] Outlines and selection highlights (three.js OutlinePass, Babylon highlight layer, RealityKit)
- [ ] Glow / emissive bloom per object (Babylon glow layer)
- [ ] Contact shadows / ground shadow catcher; shadow-only material (SceneKit shadowOnly, RealityKit grounding shadows, three.js ShadowMaterial)
- [ ] Decals projected onto meshes (three.js DecalGeometry, Babylon, Godot)
- [ ] Order-independent transparency
- [ ] Light baking / lightmaps (three.js, Godot, Filament)
- [ ] Global illumination (Godot SDFGI/VoxelGI)
- [ ] Volumetric lighting and fog (Godot, Filament)
- [ ] Render to texture / secondary cameras into textures (SceneKit, three.js render targets)
- [ ] Multiple viewports and split screen
- [ ] Stereo / visionOS immersive rendering
- [ ] Occlusion culling (beyond frustum)
- [ ] Debug views: normals, wireframe overlay for every material, bounding boxes, light gizmos (SceneKit debugOptions, three.js helpers)

## Materials
- [ ] Shader modifiers / node-based material graph (SceneKit shader modifiers, RealityKit Shader Graph, three.js TSL, Babylon Node Material)
- [ ] Toon / cel shading and other stylized models (three.js MeshToonMaterial)
- [ ] Matcap material (three.js MeshMatcapMaterial)
- [ ] Video textures (SceneKit, RealityKit VideoMaterial, three.js VideoTexture)
- [ ] Cube-map and 3D textures in materials
- [ ] Parallax / height mapping
- [ ] Triplanar mapping
- [ ] Detail maps / texture blending (terrain splatting)
- [ ] Render state for PBR: depth write/test, color mask, wireframe (#114)

## Geometry
- [ ] Lines and line widths, line materials (three.js Line2/LineMaterial)
- [ ] Point clouds with point size
- [ ] Sprites / screen-aligned quads with size attenuation (three.js Sprite)
- [ ] 2D text that is not extruded (#119)
- [ ] Terrain / heightmap geometry
- [ ] Constructive solid geometry in the scene graph (SwiftMesh has boolean meshes)
- [ ] Procedural geometry modifiers: bend, twist, noise (Babylon, Blender-style)
- [ ] GPU tessellation and displacement (SceneKit tessellator)

## Animation
- [ ] Animation along a path / spline (SceneKit follow, three.js curves)
- [ ] Tweening of any property (three.js tween, RealityKit FromToByAnimation)
- [ ] Physics-based springs and spring animations (RealityKit, SwiftUI-style)
- [ ] Animation retargeting between skeletons
- [ ] GPU skinning for all renderers (CPU skinning today is slow in Debug)
- [ ] Constraint influence factors (SceneKit)

## Physics and interaction
- [ ] Physics joints: hinge, ball-and-socket, slider, fixed (SceneKit, RealityKit, Jolt)
- [ ] Collision and contact callbacks, trigger volumes (SceneKit contact delegate, RealityKit CollisionEvents)
- [ ] Physics fields: gravity, vortex, drag, noise (SceneKit SCNPhysicsField)
- [ ] Character controller (Jolt has one)
- [ ] Vehicles (SceneKit SCNPhysicsVehicle)
- [ ] Soft bodies and cloth
- [ ] Raycasts against physics (vs. render geometry)
- [ ] Gestures and manipulators: drag, rotate and scale objects; transform gizmos (RealityKit installGestures, three.js TransformControls)
- [ ] Camera controllers: first person, fly, map, follow camera (three.js controls)

## Architecture
- [ ] Entity-component-system or components on nodes (RealityKit, Godot)
- [ ] Presentation tree / interpolated rendering state (SceneKit presentation)
- [ ] Scene serialization to a native format (#52), prefabs / reusable subtrees
- [ ] Asset metadata: up axis, units, frame rate
- [ ] Spatial audio with occlusion and reverb (RealityKit)
- [ ] Accessibility for 3D content (RealityKit accessibility components)

- `2026-10-22T14:05:30Z`: Superseded by Documentation/Features.md.

---

## 153: Game demo: 3D platformer like SceneKit's Fox

+++
status: closed
priority: low
kind: feature
labels: deferred, area:demo, effort:xl
created: 2026-10-22T01:56:58Z
updated: 2026-11-12T04:35:00Z
closed: 2026-11-12T04:35:00Z
+++

A small playable platformer, in the spirit of Apple's SceneKit Fox demo, to exercise the engine as a whole.

Gameplay: a rigged character runs, jumps and collects items across platforms; a follow camera; simple hazards or enemies.

Exercises: skinning and animation blending (idle, run, jump via the AnimationStateMachine), physics with a character controller (Jolt has one; see #152), collision callbacks/triggers for pickups, follow camera, particles and audio for pickups, shadows, PBR.

Asset candidates (verify each license before adding; prefer CC0 glTF so no conversion or credits):
- Quaternius (quaternius.com): CC0 low-poly animated characters (walk, run, jump, idle) and platformer/environment packs.
- Kenney (kenney.nl): CC0 Platformer Kit, Animated Characters, props and level pieces.
- KayKit (kaylousberg.itch.io): rigged characters with many animations; free tiers CC0.
- Mixamo: auto-rig plus animation library; FBX (needs Blender conversion) and raw files probably not redistributable, so a poor fit for a public repo.
- Sketchfab, Poly Pizza: filter by animated + CC0/CC-BY; CC-BY needs credit.
- Already on disk: Khronos glTF sample assets (Fox, CesiumMan, BrainStem) for testing only; not a game kit.

Suggested start: a Quaternius character with Kenney's Platformer Kit.

Related: #151 (demos for every feature), #152 (feature gaps: character controller, contact callbacks, follow camera).

- `2026-11-12T04:35:00Z`: Closed: not planned.

---

## 154: Manipulation widgets: transform gizmos for moving, rotating and scaling nodes

+++
status: closed
priority: medium
kind: feature
created: 2026-10-22T14:49:36Z
updated: 2026-10-23T13:13:51Z
closed: 2026-10-23T13:13:51Z
+++

Add on-screen manipulators for editing nodes in a SceneView, like three.js TransformControls, RealityKit's installGestures, Unity and Godot gizmos.

Want:
- Translate (axis arrows, plane handles, free), rotate (axis rings, trackball), scale (axis and uniform) handles.
- World or local space; snapping to a grid, angle step or scale step.
- Handles drawn on top of the scene at a constant screen size, highlighted on hover.
- Picking via hit testing; dragging along a constrained axis or plane in screen space.
- Undo-friendly change callbacks (begin, change, end).
- Touch gestures (drag, pinch, rotate) on iOS and visionOS, mouse on macOS.

Uses: the demo inspector, a future scene editor, and save/load round trips (#52).

Related: Documentation/Features.md rows 'Gestures and transform gizmos' and 'Scene inspector and editor'.

- `2026-10-23T13:13:51Z`: Done in SceneSprocketsGizmos (TransformGizmo). Remaining: trackball and pinch/rotate (#178), touch drag (#173).

---

## 155: Make scene graph changes observable to SwiftUI

+++
status: closed
priority: medium
kind: enhancement
labels: effort:m, area:scenegraph
created: 2026-10-22T15:22:08Z
updated: 2026-10-23T13:43:56Z
closed: 2026-10-23T13:43:56Z
+++

SceneGraph and SceneGraph.Node are plain classes. SwiftUI views that read them (for example an outline of the node tree, or an inspector showing a node's label or transform) do not update when the graph changes.

SceneSprocketsComposer needs this to show a live scene tree and inspector while editing.

Expected: changing a node's children, label, content or transform invalidates SwiftUI views that read those properties. Options include `@Observable` on Node/SceneGraph, or a revision value that views can observe.

Constraint: the renderer reads the graph every frame. Observation must not add noticeable per-frame cost (for example, from transform changes during animation or physics).

- `2026-10-23T13:43:56Z`: Fixed: SceneGraph and SceneGraph.Node are @Observable; caches, revisions and parent are @ObservationIgnored so render-time reads/cache writes don't invalidate. Cost (Release, 1000 nodes, set every transform + traverse each frame): 0.11 -> 0.17 ms/frame. Composer's transformRevision workaround can now go.

---

## 156: Scene archive: scene.json for the graph

+++
status: closed
priority: medium
kind: feature
created: 2026-10-22T15:28:24Z
updated: 2026-10-22T16:13:26Z
closed: 2026-10-22T16:13:26Z
+++

Part of #52. Write and read a .scenesprocketsd package directory with scene.json describing the graph. Codable on the domain types (no shadow types): Node (label, local transform, pivot, visibility, opacity, category and light masks, rendering order, children), Shape (regenerated on load), Light, Camera (perspective, orthographic), Environment, Fog, PostProcessing. Materials through a codec registry the renderer modules register (PBR, Blinn-Phong). Mesh content comes from the issues for glTF references and generated meshes. Done when a round-trip test (write, read, compare) passes for a scene with shapes, lights and cameras.

- `2026-10-22T16:13:26Z`: Done: SceneArchive writes and reads .scenesprocketsd packages (scene.json + textures). Round-trip tests pass. Follow-ups: #159-#165.

---

## 157: Scene archive: keep glTF content by reference

+++
status: closed
priority: medium
kind: feature
labels: effort:l, area:document
created: 2026-10-22T15:28:24Z
updated: 2026-10-25T01:34:52Z
closed: 2026-10-25T01:34:52Z
+++

Part of #52. When a glTF is loaded into a scene, tag each imported node with its source asset and glTF node index. Writing a scene copies the original glTF (with its buffers and images) into the package; scene.json refers to it (asset, node index) instead of storing meshes or materials. Reading runs the glTF loader and splices the nodes back in. Transform and visibility changes on imported nodes are stored as overrides in scene.json; decide what to do for material or mesh changes (override or fall back to writing the mesh as generated). Done when a scene with a loaded glTF round-trips, including a moved imported node.

\- `2026-10-23T13:45:09Z`: Punted by auto-issue-fixer. Read GLTFSceneGraph.swift and the archive code. Punting: needs decisions. (1) Same as #158: the core archive has no glTF dependency, so this needs a content hook on SceneArchive implemented in SceneSprocketsPBR — best designed once for #157 and #158 together. (2) The issue leaves open what to do when an imported node's material or mesh is edited (override vs fall back to #158's generated-mesh path). (3) One glTF node can become several scene nodes (GLTFSceneGraphBuilder.node(_:) returns [Node], e.g. multi-material or instanced meshes), so the reference needs a sub-index or a rule. Unblocker: decide the hook design (see #158 comment) and pick the override rule; then this is implementable.
\- `2026-10-24T11:44:52Z`: Decided: the glTF stored in the package must be complete and match the current scene. Composer is not a detailed glTF editor: imported glTFs are treated as mostly complete units. Detailed edits go through a separate 'explode' feature that converts the glTF node tree into scene graph nodes (see new issue).
\- `2026-10-25T01:01:53Z`: Decision (user): the glTF writer lives in SceneSprocketsPBR, as GLTFSceneGraph+Export.swift next to the importer GLTFSceneGraph.swift. SwiftGLTF already does file-level writing (Codable Document, GLTFWriter.glbData, Container.write(to:embedResources:)), so the new code only maps a SceneGraph to a glTF Document: meshes to accessors and buffer views, PBR and Blinn-Phong materials, nodes, KHR lights and cameras. Keeping both directions in one target allows read-write-read round-trip tests. Both may later move together into a SceneSprocketsGLTF target if they grow.
\- `2026-10-25T01:34:52Z`: Done.
- Core: SceneGraph.ModelSource holds a model file and the files it loads, as Data, so saving works in the App Sandbox after access has ended. It is stored on Node.modelSource (copied by clone()). The new ArchivableModelLoader hook on SceneArchive (modelLoader): a node with a modelSource is saved as {"model": "models/N/<file>"} plus its own fields (label, transform, visibility...); its content and subtree are not written. Identical sources share one folder. Reading loads the file with the loader, splices its content and children under the saved node, and rebuilds modelSource from the package folder, so re-saving keeps the reference. Without a loader, the subtree is saved like any other (meshes through #158's codec).
- SceneSprocketsPBR: ModelFile.load sets modelSource on glTF roots (main file + external buffers and images). ModelFileLoader implements the hook.
- Composer (per the 'mostly complete units' decision): nodes inside an imported model are locked. A click or context-menu pick inside one picks the model root. Nothing can be inserted, created or moved into a model (reparent refuses; insert falls back to the root; assistant tools explain why). Editing inside is #183 (explode).
- Not covered: Model I/O formats (USDZ, OBJ...) are not kept by reference; their meshes are saved through #158. glTF animations are still not imported (ModelFile.load drops them).
Tests: ModelReferenceArchiveTests.loadedGLTFIsKeptByReference (gltf + external .bin copied, moved root kept, mesh count, modelSource equal, re-save gives identical scene.json) and withoutALoaderTheSubtreeIsSaved; Composer insertedGLTFIsKeptByReference.

---

## 158: Scene archive: write generated meshes as glTF

+++
status: closed
priority: medium
kind: feature
labels: effort:m, area:document
created: 2026-10-22T15:28:25Z
updated: 2026-10-25T01:27:58Z
closed: 2026-10-25T01:27:58Z
+++

Part of #52. Meshes built in code (MetalMesh from SwiftMesh: dice, gears, hand-built geometry) are written into the package as glTF, with their materials and textures (read back from the GPU), and scene.json refers to them. SwiftGLTF main can build documents from scratch (public initializers, settable Document, Container(document:binaryBuffer:url:), see its AuthoringTests). Done when a scene with generated dice round-trips.

\- `2026-10-23T13:44:43Z`: Punted by auto-issue-fixer. Looked at SceneGraph+Archive.swift (the mesh-not-a-shape branch) and target deps. Punting: needs two design decisions. (1) Where the glTF writer lives: the core SceneSprockets target has no SwiftGLTF dependency (only SceneSprocketsPBR does). Options: add SwiftGLTF to core, or add a mesh-codec hook to SceneArchive (like materialTypes) and implement it in SceneSprocketsPBR. (2) Materials: the issue says write materials and textures into the glTF, but scene.json already archives Blinn-Phong/PBR materials and textures. Should the glTF carry geometry only (materials stay in scene.json), or also materials? My suggestion: hook in SceneSprocketsPBR, geometry-only glTF (MetalMesh -> Mesh -> glTF primitives per submesh).
\- `2026-10-24T11:26:48Z`: Punted again by auto-issue-fixer: the two design questions in the previous comment are still open. Unblocker: confirm 'mesh-codec hook in SceneSprocketsPBR, geometry-only glTF' (or pick another option).
\- `2026-10-24T11:44:52Z`: Decided: SwiftGLTF supports writing; the glTF carries materials too (not geometry only). Still open: where the writer lives (core vs hook in SceneSprocketsPBR).
\- `2026-10-25T01:01:54Z`: Decision (user): the glTF writer lives in SceneSprocketsPBR, as GLTFSceneGraph+Export.swift next to the importer GLTFSceneGraph.swift. SwiftGLTF already does file-level writing (Codable Document, GLTFWriter.glbData, Container.write(to:embedResources:)), so the new code only maps a SceneGraph to a glTF Document: meshes to accessors and buffer views, PBR and Blinn-Phong materials, nodes, KHR lights and cameras. Keeping both directions in one target allows read-write-read round-trip tests. Both may later move together into a SceneSprocketsGLTF target if they grow.
\- `2026-10-25T01:27:57Z`: Done.
- Core: a new ArchivableMeshCodec protocol on SceneArchive (meshCodec). A mesh that is not a shape is written as mesh.file (a package path) next to its materials and shadow flags. Without a codec it is still skipped with a warning. Nodes sharing a mesh share one file, and share the decoded mesh on read. The archive capture (#238) now carries arbitrary files, not only textures.
- SceneSprocketsPBR: GLTFMeshCodec in GLTFSceneGraph+Export.swift writes meshes/N.glb with every vertex attribute (glTF names, '_'-prefixed names for bitangents and 3-float tangents), one primitive per submesh, and glTF materials: PBR values, Blinn-Phong approximated (diffuse to base color, shininess to roughness), and core textures referenced as ../textures/N.png, shared with scene.json.
- Mesh extras record the attribute order and buffer layout, so reading restores the exact vertex descriptor and data.
- scene.json keeps the exact materials, so reading uses only the geometry from the glTF.
- Not saved: morph targets and skins inside the MetalMesh (warned).
- Enabled in the Composer (inserted models' meshes now survive saving; the 'not saved' insert alert is gone) and the Demo snapshot archive.
Tests: core generatedMeshesRoundTripAsGLTF (both buffer layouts; glTF validates; textures referenced; shared file; exact attribute bytes, descriptor, indices; materials). Composer insertedMeshesAreSavedWithTheDocument. Demo generatedDiceRoundTrip (dice demo saves and reads back every mesh).

---

## 159: Scene archive: make scene.json easier to read

+++
status: closed
priority: low
kind: enhancement
labels: effort:s, area:document
created: 2026-10-22T16:11:22Z
updated: 2026-10-23T14:07:13Z
closed: 2026-10-23T14:07:13Z
+++

Part of #52. Synthesized Codable writes enums as objects ({"directional": {}}, {"none": {}}) and SIMD vectors and matrices one number per line. Write simple enums as strings and vectors as compact arrays, keeping the format stable for reading. See ~/Desktop/shadows.scenesprocketsd (scenesprockets-demos --save shadows).

- `2026-10-23T14:07:13Z`: Fixed: LightType and BlendMode are String-raw enums written as strings; Background .none is "none"; number arrays (vectors, matrices) are compacted onto one line after encoding. Old synthesized enum objects still decode. Tests sceneJSONIsReadable, oldEnumFormatStillReads.

---

## 160: Scene archive: save ShaderMaterial

+++
status: closed
priority: low
kind: feature
labels: effort:m, area:document
created: 2026-10-22T16:11:22Z
updated: 2026-10-23T14:22:53Z
closed: 2026-10-23T14:22:53Z
+++

Part of #52. ShaderMaterial is not archivable: its shaders are compiled functions. Save a reference to the shader (library and function names, or source) plus parameters (floats, vectors, matrices, textures via the archive context; buffers as data). Seen in scenekit-features: 'Red Pane'.

- `2026-10-23T14:22:53Z`: Fixed: ShaderMaterial is ArchivableMaterial. Saves library name (SceneArchive.shaderLibraries, new; sample shaders built in), function names, parameters (floats, vectors, float4x4, textures, CPU-readable buffers), isTransparent and render state. Samplers warn (#180); specialized functions and unregistered libraries are skipped with a warning via new ArchivableMaterial.archiveProblem(context:). Demo save registers ShaderMaterial. Tests shaderMaterialRoundTripsByReference, shaderMaterialFromAnUnregisteredLibraryIsSkipped.

---

## 161: Scene archive: save animation, constraints and actions

+++
status: closed
priority: medium
kind: feature
labels: effort:l, area:document
created: 2026-10-22T16:11:22Z
updated: 2026-10-23T13:53:26Z
closed: 2026-10-23T13:53:26Z
+++

Part of #52. Not saved yet: animation clips and players, constraints, running actions. Closure-based ones (Constraint.transform, Action.custom/run, custom animation properties) cannot be saved; decide whether to skip them with a warning or replace them with named, registered behaviors. Seen in shadows and scenekit-features (spinning torus, look-at constraints).

- `2026-10-23T13:53:26Z`: Constraints done: saved in scene.json with node references as child-index paths from the root, resolved after the tree is read; .transform (closure) skipped with a warning. Test constraintsRoundTripWithNodeReferences. Animation and actions split to #179 (Action is closure-based; needs a data model).

---

## 162: Scene archive: save morph targets, skins, physics, particles, audio, levels of detail

+++
status: closed
priority: medium
kind: feature
labels: effort:l, area:document
created: 2026-10-22T16:11:22Z
updated: 2026-10-24T11:29:39Z
closed: 2026-10-24T11:29:39Z
+++

Part of #52. Node features not saved yet: morph targets and weights, skins and skin vertices, physics bodies, particle systems (MetalSprocketsParticles' ParticleSystem is already Codable), audio players, levels of detail. Each warns today.

---

## 163: Scene archive: store PBR uniforms field by field

+++
status: closed
priority: low
kind: enhancement
labels: effort:s, area:document
created: 2026-10-22T16:11:22Z
updated: 2026-10-23T14:10:35Z
closed: 2026-10-23T14:10:35Z
+++

Part of #52. PBRSceneMaterial saves PBRMaterialUniforms as raw bytes with a size check, so archives break whenever MetalSprocketsPBR changes the struct layout. Encode the fields by name (factors, texture slots with transforms and texCoord sets, extension parameters) so archives survive layout changes and are readable.

- `2026-10-23T14:10:35Z`: Fixed: PBR uniforms saved by name under 'parameters' (factors, flags, alpha mode, texture slots with transform/texCoord/enabled); missing fields keep defaults. Mesh-derived flags (hasTangents, hasNormals, isPointOrLine) are set at draw time and not saved. Old raw-byte archives still read. Tests pbrUniformsAreStoredByName, rawPBRUniformsStillRead.

---

## 164: Scene archive: samplers, texture transforms and more texture formats

+++
status: closed
priority: low
kind: enhancement
labels: effort:m, area:document
created: 2026-10-22T16:11:23Z
updated: 2026-10-23T14:14:45Z
closed: 2026-10-23T14:14:45Z
+++

Part of #52. Not saved yet: sampler states (textures load with linear repeat), PBR animatable texture transforms, mip levels (regenerated, not stored), cube and 3D textures, compressed formats (ASTC, BC). Float textures are raw bytes; consider EXR.

- `2026-10-23T14:14:45Z`: PBR animatable texture transforms done: stored by name with their slot name, offset, rotation and scale (test pbrTextureTransformsRoundTrip). Samplers, stored mips, cube/3D, compressed formats and EXR split to #180 (samplers need their descriptor kept; MTLSamplerState cannot be read back).

---

## 165: Open and save .scenesprocketsd documents in the demo app

+++
status: closed
priority: low
kind: feature
labels: deferred, area:demo, effort:s
created: 2026-10-22T16:11:23Z
updated: 2026-10-24T14:21:10Z
closed: 2026-10-24T14:21:10Z
+++

Part of #52. Register a UTType for .scenesprocketsd (a package) and add open/save to the demo app, for example with DocumentGroup, so archives can be inspected and edited. Today only scenesprockets-demos --save writes them, and nothing reads them except tests.

- `2026-10-24T14:21:10Z`: Closing: the Composer (DocumentGroup, .scenesprocketsd UTType) opens and saves these documents now.

---

## 166: Geometry highlighting: show selected and hovered nodes in a SceneView

+++
status: closed
priority: medium
kind: feature
created: 2026-10-22T17:48:50Z
updated: 2026-10-23T13:24:20Z
closed: 2026-10-23T13:24:20Z
+++

Add a way to highlight nodes in a SceneView, for selection and hover feedback in an editor (like Reality Composer, Unity and Godot).

Want:
- Highlight a set of nodes (with or without their descendants).
- Styles: outline (silhouette) drawn on top of the scene, and optionally a tint or wireframe overlay.
- Works for all material families (BlinnPhong, PBR, shader materials) without changing the materials.
- Separate styles for selected and hovered.
- Low cost when nothing is highlighted.

Uses: SceneSprocketsComposer (selection in the scene tree and preview), the demo inspector, and the hover highlight that the transform gizmos need (#154).

- `2026-10-23T13:24:20Z`: Done: SelectionOutline (SceneSprocketsGizmos). Depth bug tracked in #172.

---

## 167: Transform gizmo: touch support on iOS and visionOS

+++
status: closed
priority: medium
kind: feature
created: 2026-10-22T18:03:48Z
updated: 2026-10-23T13:13:16Z
closed: 2026-10-23T13:13:16Z
+++

Follow-up to #154. SceneView routes a drag to the manipulator only when the pointer hovers over a handle (onContinuousHover), so on touch screens without a pointer the gizmo cannot be dragged and camera control takes the drag. Decide at touch-down instead (hit test the start location, then suppress camera control for that gesture), and add pinch/rotate gestures for scale and rotate.

- `2026-10-23T13:13:16Z`: Covered by #173 (decide at press, not hover).

---

## 168: Transform gizmo: view-aligned rotate ring and trackball

+++
status: closed
priority: low
kind: enhancement
labels: effort:m, area:ui
created: 2026-10-22T18:03:48Z
updated: 2026-10-23T14:17:56Z
closed: 2026-10-23T14:17:56Z
+++

Follow-up to #154. Rotate mode has the three axis rings only. Add a ring facing the camera (rotate about the view axis) and free trackball rotation inside the rings, like three.js TransformControls and Blender.

- `2026-10-23T13:22:41Z`: Related: #178 (touch pinch/rotate) was split off; trackball stays here.
- `2026-10-23T14:17:57Z`: Fixed: rotate mode has a white view-aligned ring (1.1x radius) that turns about the view direction, and a trackball inside the rings (.center) that turns freely with the drag (0.01 rad/point, not snapped). The inner 60% of the rings is always the trackball, since edge-on rings project through the center. Tests viewRingRotatesAboutTheViewDirection, trackballTurnsTheNearSideWithTheDrag.

---

## 169: Transform gizmo: dim hidden ring halves and handles pointing at the camera

+++
status: closed
priority: low
kind: enhancement
labels: effort:s, area:ui
created: 2026-10-22T18:03:49Z
updated: 2026-10-23T14:13:06Z
closed: 2026-10-23T14:13:06Z
+++

Follow-up to #154. Ring halves behind the gizmo's center draw like the front halves, and an axis pointing at the camera collapses to a dot that is hard to grab. Draw back halves dimmer and hide or fade handles that face the camera.

- `2026-10-23T14:13:06Z`: Fixed: rotate rings draw their back half (behind the center) dimmer and thinner; translate/scale axes pointing at the camera and planes seen edge-on fade out, and fully faded handles are not picked. Tests handlesPointingAtTheCameraFade, ringsSplitIntoFrontAndBackHalves. Look not checked by eye.

---

## 170: Demo: undo for gizmo edits and a transform inspector

+++
status: closed
priority: low
kind: enhancement
labels: deferred, area:demo, effort:m
created: 2026-10-22T18:03:49Z
updated: 2026-10-24T14:21:10Z
closed: 2026-10-24T14:21:10Z
+++

Follow-up to #154. TransformGizmo has onBegin/onChange/onEnd, but the demo app does not record undo steps or show the selected node's transform. Register undo with the window's UndoManager on onBegin/onEnd, and show position, rotation and scale in the inspector.

- `2026-10-24T14:21:10Z`: Closing: the Composer has undo for gizmo edits and an editable transform inspector now.

---

## 171: TransformGizmo sizing: constant screen size vs scaling with the camera

+++
status: closed
priority: low
kind: enhancement
labels: effort:s, area:ui
created: 2026-10-22T18:51:28Z
updated: 2026-10-24T11:30:21Z
closed: 2026-10-24T11:30:21Z
+++

TransformGizmo keeps a constant size on screen: `size` (110 view points) is converted to world units each frame with `SceneViewport.worldSizeOfPoint`. So the gizmo does not change size when the camera zooms or moves. This is what Unity, Godot and Blender do.

In SceneSprocketsComposer this felt wrong: the user expected the gizmo to change size with the camera.

Decide the behavior, and maybe make it an option:
- Screen size (current): always easy to grab, but it gives no depth cue and can look large next to small objects.
- World size: scales with distance like the scene; can become too small or too large to use.
- Hybrid: screen size, clamped to a world size range or scaled by a fraction of the target bounds.

Related: #154 (transform gizmo).

- `2026-10-24T11:30:21Z`: Added TransformGizmo.worldSize (opt-in, world units). Default stays screen size; Composer not switched. Hybrid (clamped) mode not added.

---

## 172: SelectionOutline draws over objects in front of the selection

+++
status: closed
priority: medium
kind: bug
labels: area:ui, effort:m
created: 2026-10-22T21:55:34Z
updated: 2026-10-23T13:38:09Z
closed: 2026-10-23T13:38:09Z
+++

The selection outline (SelectionOutline, #166) shows through objects that are in front of the selected node. Seen in SceneSprocketsComposer.

Cause: SelectionOutline draws JumpFloodOutlineRenderPipeline with `.always` (x-ray). SceneView uses memoryless depth when there are no post passes, so the overlay passes cannot depth-test against the scene.

Fix options:
- Keep the scene depth when an overlay needs it (store depth, private storage, like the post passes), and draw the outline with `.greaterEqual` (reversed depth). The mask carries depth in its green channel, so the mask texture must be `.rg32Float`.
- Make x-ray an option (Blender shows hidden parts fainter).

MetalSprocketsAddOns JumpFloodOutlineDemoView shows the depth-tested setup.

- `2026-10-23T13:38:10Z`: Fixed: SelectionOutline is depth-tested by default (xray option for the old behavior). Mask is .rg32Float with reversed-depth projection; outline pass loads scene depth and tests .greaterEqual. SceneView keeps depth (private, stored) when it has an overlay. Tests: SelectionOutlineTests.

---

## 173: Gizmo handles need a hover before a click works

+++
status: closed
priority: medium
kind: bug
labels: area:ui, effort:s
created: 2026-10-22T21:55:34Z
updated: 2026-10-23T13:32:43Z
closed: 2026-10-23T13:32:43Z
+++

Clicking a TransformGizmo handle without moving the pointer over it first does not drag the handle. You have to hover, then press. Seen in SceneSprocketsComposer.

Cause: SceneView enables the manipulator drag only when `isHoveringManipulator` is true (set by `onContinuousHover`), with `highPriorityGesture(..., including: hovering ? .gesture : .subviews)`. If the press comes before a hover update, or on touch devices (no hover), the drag goes to camera control instead. Turning on `.gesture` while hovering was also how the camera was kept off the gizmo drag.

Fix:
- Attach the manipulator drag as a simultaneous gesture, always enabled. At drag start, hit-test the manipulator at `startLocation`; if it misses, ignore the rest of the drag.
- Tell Interaction3D camera control to ignore drags that start on the manipulator, with the drag filter from Interaction3D #38. No hover gating, no gesture masks.
- Works the same on iOS and visionOS.

Blocked on Interaction3D #38. Related: #154.

- `2026-10-23T13:32:43Z`: Fixed: manipulator drag is a simultaneous gesture that hit-tests at drag start; camera control uses interactionDragFilter (Interaction3D #38). No unit test: SwiftUI gesture routing isn't reachable from unit tests; verify by hand in the composer/demo (click a handle without hovering first, and on iOS).

---

## 174: Move the transform gizmo to Interaction3D

+++
status: open
priority: low
kind: task
labels: area:ui, effort:l, deferred
milestone: Demo
created: 2026-10-22T22:00:05Z
updated: 2026-11-23T02:14:51Z
+++

TransformGizmo (SceneSprocketsGizmos, #154) is mostly not about scene graphs: handle layout, picking, drag math along axes, planes and rings, snapping, and screen-size scaling. Other MetalSprockets apps could use it. Interaction3D is the home for 3D interaction (camera controls, rotation widget), so move the gizmo there, and keep a thin SceneSprockets adapter.

What ties it to SceneSprockets now:
- `target: SceneGraph.Node` and `onBegin/onChange/onEnd(SceneGraph.Node)`. Replace with a transform the caller owns: a `Binding<Transform3D>` or get/set closures, plus the parent world transform for local space.
- `SceneViewport`: camera matrix, projection, view and drawable size, `ray(through:)`, `project`, `worldSizeOfPoint`. Interaction3D needs its own small viewport type (GeometryLite3D has ViewProjection), or the gizmo takes one.
- `SceneViewManipulator` conformance and `overlay(viewport:) -> AnyElement`: keep in SceneSprockets as the adapter.

Drawing: the gizmo draws with MetalSprocketsAddOns GraphicsContext3D. Interaction3D does not depend on MetalSprockets. Options:
- Interaction3D owns the geometry (handle outlines as 3D polylines, colors, hover and active state); SceneSprockets (or AddOns) draws them.
- Or draw with SwiftUI Canvas over the view in Interaction3D: no Metal, but no depth.

Gestures: do this together with Interaction3D #38 (drag filter), so the gizmo and camera control share one gesture model with simultaneous gestures. Then SceneView's hover gating goes away (#173).

After the move: SceneSprocketsGizmos keeps SelectionOutline (or it moves too), and the demo app and SceneSprocketsComposer use the Interaction3D gizmo through the adapter.

Leaning toward: Interaction3D owns the gizmo geometry and math (no Metal); drawing moves to MetalSprocketsAddOns, which depends on Interaction3D. The gesture model is still undecided (#38, #173). PathPointGizmo and ManipulatorGroup (#619) would move the same way.

---

## 175: Composer: save a preview PNG inside the document bundle

+++
status: closed
priority: medium
kind: feature
labels: area:composer, area:document, effort:m
created: 2026-10-23T13:03:28Z
updated: 2026-10-24T14:42:46Z
closed: 2026-10-24T14:42:46Z
+++

When saving a .scenesprocketsd bundle, render the scene offscreen and write a PNG into the bundle (for example `Preview.png`).

The Quick Look preview extension and a future thumbnail extension can then show the PNG directly. They do not need to load the scene or start Metal rendering, which is slow and heavy in an extension.

- Render at a fixed size (for example 1024 px on the longest side) from the editor camera, or from the scene camera if there is one.
- Quick Look: show the PNG if it exists. If it does not, fall back to `QuickLookPreviewView` (a live render).
- Add a thumbnail extension (`com.apple.quicklook.thumbnail`) that returns the PNG.

Blocked on #52 (save and load a scene graph).

- `2026-10-24T11:27:01Z`: Punted by auto-issue-fixer: blocked on #52 (still open). Re-queued after #52 in this run.
- `2026-10-24T14:21:10Z`: Undeferred: the Composer already saves and loads .scenesprocketsd bundles through SceneArchive, so the block on #52 no longer stops this.
- `2026-10-24T14:42:46Z`: Done: saving writes Preview.png (1024×768, from the first camera node or a framed default camera), and Quick Look shows it, falling back to the live render. The thumbnail extension is split out into its own issue, because it needs a new Xcode target.

---

## 176: Composer: Render tab camera settings should override the scene camera node

+++
status: closed
priority: medium
kind: bug
labels: area:composer, area:preview, effort:s
created: 2026-10-23T13:03:28Z
updated: 2026-10-23T13:34:56Z
closed: 2026-10-23T13:34:56Z
+++

The Render tab field of view and near/far clip apply only when the scene has no camera node. If the scene has a camera node, SceneView uses that camera's projection, and the settings do nothing. They should always apply in the editor preview: the editor camera is our own orbit camera, not the scene camera.

Needs a SceneView change: it picks the projection from the first camera node (or `pointOfView`) in drawing, `viewport()` and hit testing, and falls back to `defaultCamera` only when there is none. Add a way to force the projection, for example: when `cameraMatrix` is set without `.allowsCameraControl` (a free camera), use `defaultCamera`; or add a `projection` override parameter.

Also remove the "Used when the scene has no camera node." note from the Render tab.

- `2026-10-23T13:34:56Z`: Fixed: SceneView(camera:) / SceneGraphElement(cameraOverride:) replace the camera node's camera; the composer passes its Render tab camera. Test cameraOverrideReplacesCameraNodeProjection.

---

## 177: Composer: use Interaction3D camera control instead of OrbitCamera gestures

+++
status: closed
priority: medium
kind: task
labels: area:composer, area:preview, effort:s
created: 2026-10-23T13:03:28Z
updated: 2026-10-23T13:50:27Z
closed: 2026-10-23T13:50:27Z
+++

ScenePreviewView has its own orbit, pan and zoom gestures (OrbitCamera), because SceneView's Interaction3D camera control beat the gizmo's drag. Once Interaction3D can ignore drags that start on the gizmo (Interaction3D #38) and SceneView uses it (#173), go back to Interaction3D:

- SceneView `.allowsCameraControl` with our `cameraMatrix` binding, or `interactiveCamera(cameraMatrix:)` on the preview.
- Keep Frame Selection and Reset: they set the camera matrix (and orbit target).
- Remove OrbitCamera's gesture code, and the scroll wheel and magnify handlers in ScenePreviewView.

Blocked on Interaction3D #38 and #173.

- `2026-10-23T13:50:27Z`: Fixed: ScenePreviewView uses SceneView .allowsCameraControl (Interaction3D) with a cameraMatrix binding and the new SceneView cameraTarget; OrbitCamera replaced by EditorCamera (framing only); custom drag/magnify/scroll handlers removed. Gesture behavior needs a manual check in the app.

---

## 178: Transform gizmo: pinch and rotate gestures on iOS and visionOS

+++
status: closed
priority: low
kind: feature
labels: area:ui, effort:m
created: 2026-10-23T13:13:51Z
updated: 2026-10-23T14:28:06Z
closed: 2026-10-23T14:28:06Z
+++

Follow-up to #154. On iOS and visionOS: pinch to scale and two-finger rotate to rotate the selected node. Touch drag on handles is #173; trackball rotation is #168.

- `2026-10-23T14:28:06Z`: Implemented: SceneViewManipulator gets two-finger hooks (claimsTwoFingerGesture/begin/change/end, default no-op). On iOS/visionOS SceneView adds a simultaneous Magnify+Rotate gesture; gestures starting within the gizmo's size of its center go to TransformGizmo (uniform scale, twist about the view direction, snapped), and Interaction3D's interactionMagnifyFilter keeps the camera from zooming with them. Test pinchAndTwistScaleAndTurnTheTarget. Not verified on iOS: the iOS build fails earlier in dependencies (#181); the gesture code was type-checked by enabling it on macOS temporarily.

---

## 179: Scene archive: save animation clips and running actions

+++
status: open
priority: medium
kind: feature
labels: area:document, effort:l
milestone: Physics-and-Scene
created: 2026-10-23T13:53:20Z
updated: 2026-11-20T06:32:46Z
+++

Scene archives do not save running actions or animation, so a saved scene loses its motion (seen in shadows and scenekit-features: the spinning torus). Split from #161 (constraints are saved there).

- Actions are runner closures, so none can be saved, not even move(by:). Saving needs a Codable description of each built-in kind (move, rotate, scale, fade, hide, wait, sequence, group, repeat, ...) plus timing mode and speed; custom/run actions and TimingMode.custom stay unsaveable. The running state (elapsed time, eased fraction, sequence index, repeat count, start values of absolute actions) is what makes resume hard: restarting from zero double-applies the finished part of relative actions.
- AnimationClip and AnimationPlayer are owned by the caller, not by nodes, so what an archive holds and what plays on load is a product choice.

Open questions:
- Resume actions exactly (save the runner tree), or restart only repeatForever actions? Proposed: exact resume.
- Should nodes own named animation players (clip with node-path targets, playing, time, speed, loop) saved in the archive? Proposed: yes.

---

## 180: Scene archive: samplers, stored mip levels, cube/3D and compressed textures

+++
status: closed
priority: low
kind: enhancement
labels: area:document, effort:m
created: 2026-10-23T14:14:45Z
updated: 2026-10-24T12:52:18Z
closed: 2026-10-24T12:52:18Z
+++

Split from #164 (PBR texture transforms are done there).

- Samplers: MTLSamplerState cannot be read back, so saving one needs its MTLSamplerDescriptor kept with it. Probably MetalSprocketsPBR (PBRMaterial.Binding) and Blinn-Phong textures keep the descriptor; then store filters and address modes. Textures load with linear repeat today.
- Mip levels: only level 0 is stored; levels are regenerated on load. Store authored mips (for example from KTX2).
- Cube and 3D textures, and compressed formats (ASTC, BC): SceneArchiveContext.encode(texture:) throws for them.
- Float textures are raw bytes; consider EXR.

- `2026-10-24T11:44:53Z`: Decided: yes, keep sampler descriptors with textures so filters and address modes can be saved.
- `2026-10-24T11:53:26Z`: Sampler part depends on MetalSprocketsPBR #21.
- `2026-10-24T12:52:18Z`: Done: samplers (PBR via MetalSprocketsPBR #21; Blinn-Phong Source.texture now takes an MTLSamplerDescriptor), stored mip levels, 2D array/cube/cube array/3D textures, BC and ASTC compressed formats. Non-PNG textures are one .bin with every slice and level. Not done: EXR for float textures (still raw bytes, exact); file a new issue if wanted.

---

## 181: iOS build fails in MetalSprocketsPBR (Float16 unavailable)

+++
status: closed
priority: medium
kind: bug
labels: area:build, effort:s
created: 2026-10-23T14:27:56Z
updated: 2026-10-24T11:41:33Z
closed: 2026-10-24T11:41:33Z
+++

Found while working on #178. `xcb build -d ios` (generic/platform=iOS) fails before reaching SceneSprockets: MetalSprocketsPBR PBREnvironment.swift:26 and PBRHDROutput.swift:23 report "Float16 is unavailable in macOS", then MetalSprocketsGLTF and SceneSprocketsPBR cannot resolve MetalSprocketsPBR. The "macOS" in the message suggests an x86_64 macOS slice (Float16 is unavailable on Intel Macs) is being built. The simulator build fails anyway (no Metal 4). So the iOS-only code in SceneView (#178 two-finger gestures) has not been compiled for iOS.

- `2026-10-24T11:41:33Z`: Not reproducible. SceneSprockets, SceneSprocketsPBR, SceneSprocketsGizmos and the SceneSprocketsDemo app all build for generic iOS. Likely cause: 'xcb build -d ios' uses the default scheme (SceneSprocketsComposer, a macOS app with a macOS Quick Look extension). To check iOS: xcb build "SceneSprocketsDemo.xcodeproj/SceneSprocketsDemo" -d ios

---

## 182: Scene archive: save audio players and levels of detail

+++
status: closed
priority: medium
kind: feature
labels: effort:m, area:document
depends: 158
created: 2026-10-24T11:29:39Z
updated: 2026-11-07T15:54:11Z
closed: 2026-11-07T15:54:11Z
+++

Split from #162. Saving a scene still warns for these two node features. Audio players hold an AVAudioPCMBuffer and live in SceneSprocketsAudio, so the core archive needs a hook (or the audio file kept by reference). Levels of detail hold MetalMesh values, so they need the generated-mesh path from #158.

- `2026-11-07T15:54:12Z`: Fixed: scene archives save levels of detail (each level's distance, and its mesh as a mesh-codec file shared like node meshes; nil meshes kept) and audio players (each buffer as a CAF file in audio/, shared between players that share a buffer, plus loops and volume; position is set by SceneAudio each frame). Without a mesh codec, levels of detail are skipped with a warning. Tests: AudioAndDetailArchiveTests (both failed before the fix with the 'not saved yet' warning and nothing read back).

---

## 183: Composer: explode an imported glTF into scene graph nodes

+++
status: closed
priority: low
kind: feature
labels: effort:m, area:composer
created: 2026-10-24T11:44:53Z
updated: 2026-11-04T20:59:42Z
closed: 2026-11-04T20:59:42Z
+++

Imported glTFs are kept as mostly complete units (#157), not edited in detail. Add an Explode command that converts an imported glTF node tree into plain scene graph nodes (meshes, materials, transforms), so they can be edited and are then saved as generated content (#158).

- `2026-10-24T15:08:18Z`: Punting: nothing to explode yet. The Composer has no glTF import, and GLTFSceneGraph already turns a glTF into plain nodes. Explode only makes sense once #157 tags imported nodes as one glTF unit kept by reference, and #158 can save the exploded meshes as generated content. Unblocker: do #157 (and decide where the glTF writer lives for #158), plus a Composer 'Import glTF…' command. Explode then removes the tag from the imported subtree.
- `2026-10-25T01:01:54Z`: Unblocked: #157/#158 now have a decided writer location (SceneSprocketsPBR).
- `2026-10-25T01:34:52Z`: Unblocked: #157 and #158 are done. Explode = clear the model root's modelSource (with undo); its subtree then saves as scene nodes with meshes through the glTF mesh codec (#158).

---

## 184: Composer: environment background looks closer than the grid

+++
status: closed
priority: low
kind: task
labels: investigate, area:composer, effort:s
milestone: Correctness
created: 2026-10-24T14:09:41Z
updated: 2026-11-20T06:32:00Z
closed: 2026-11-16T22:41:36Z
+++

With the Studio environment as background, the grid looks like it runs past and under the environment's walls, so the environment seems nearer than the grid.

Checked so far: draw order is fine. SceneGraphRenderer adds the background first, and PBREnvironmentBackground draws with depth testing off, so the grid always draws over it.

My guess is perception: the Studio map shows a small room (floor, wall, corner), but the grid is an infinite plane with no distance fade, so it runs to the horizon at full brightness.

To investigate:
- Does a distance fade on GridShader (MetalSprocketsAddOns) fix it? It may need adding there.
- Does it still look wrong with an outdoor HDR?

- `2026-11-04T21:00:28Z`: Checked: GridShader in MetalSprocketsAddOns 0.2.x has no distance-fade option, so the likely fix is a change in that package (new fade parameters, tag, bump here), not in SceneSprockets. Punting: the bug is perceptual and needs a visual judgement in the running Composer (Studio vs an outdoor HDR, with and without a fade), which I cannot make from tests. Unblocker: OK to add a distance fade to GridShader in MetalSprocketsAddOns and use it in the Composer grid? And, if possible, check once with an outdoor HDR whether it still looks wrong.
- `2026-11-07T16:54:09Z`: Autonomous run: still waiting on the 2026-11-04 question (OK to add a distance fade to GridShader in MetalSprocketsAddOns?). Not changed.
- `2026-11-07T16:59:57Z`: Question 1 (decision): OK to add a distance fade to GridShader in MetalSprocketsAddOns and use it for the Composer grid?
- `2026-11-11T16:30:23Z`: Answer 1: yes
- `2026-11-16T21:55:32Z`: Auto-fixer run: punted again. Per Answer 1 the fix is a distance fade in MetalSprocketsAddOns' GridShader (still none as of 0.3.1: fragment_main has no fade input). SceneSprockets and the Composer take AddOns from GitHub (.upToNextMinor(from: "0.3.0")), so using it needs an AddOns commit, a pushed tag (0.3.2) and a version bump here; I have no permission to push or tag. Also still unverified whether the fade fixes the look (perceptual; needs a check in the running Composer with Studio and an outdoor HDR). Unblocker: OK to commit the GridShader fade in MetalSprocketsAddOns locally so you can tag and push it, then bump here?
- `2026-11-16T22:14:33Z`: Filed upstream as MetalSprocketsAddOns #127 (GridShader has no distance fade).
- `2026-11-16T22:37:33Z`: Composer grid now uses MetalSprocketsAddOns 0.3.2 GridShader fadeDistance (10...40 world units from the camera); AddOns and MetalSprockets bumped to 0.3.2 in the Composer. Builds. Not yet checked visually with the Studio environment or an outdoor HDR.

---

## 185: Composer: save editor state in the document bundle next to scene.json

+++
status: closed
priority: medium
kind: feature
labels: area:composer, area:document, effort:m
created: 2026-10-24T14:12:32Z
updated: 2026-10-24T14:45:11Z
closed: 2026-10-24T14:45:11Z
+++

The Composer loses its editor state when a document is closed. Save it in the .scenesprocketsd bundle as its own file (for example editor.json) next to scene.json, so SceneArchive and other readers can ignore it.

Candidates:
- editor camera (matrix and orbit target)
- render settings (grid, axes, statistics, frame timing, shadows, field of view, clip planes)
- gizmo mode and space
- selection
- inspector visibility

ComposerDocument writes the bundle through SceneArchive into a temporary URL. The editor file can be added to that directory before the FileWrapper is made, and read back in init(configuration:). A missing or unreadable file must fall back to defaults.

---

## 186: Composer: add lights from the + menu

+++
status: closed
priority: medium
kind: feature
labels: area:composer, effort:s
created: 2026-10-24T14:13:22Z
updated: 2026-10-24T14:27:53Z
closed: 2026-10-24T14:27:53Z
+++

The + menu adds only shapes. Add entries for directional, point and spot lights. Add the new light under the root, select it, and make it undoable, the same as EditorModel.addShape. Directional and spot lights point along the node's -Z, so give them a useful default rotation (for example angled down) and a useful default position.

---

## 187: Composer: add cameras from the + menu

+++
status: closed
priority: medium
kind: feature
labels: area:composer, effort:s
created: 2026-10-24T14:13:23Z
updated: 2026-10-24T14:28:14Z
closed: 2026-10-24T14:28:14Z
+++

Add a Camera entry to the + menu. Add the new camera under the root, select it, and make it undoable, the same as EditorModel.addShape. Good default: place it at the current editor camera's transform so it looks at what the user sees. Related: choosing a scene camera as the preview's point of view.

---

## 188: Composer: draw debug shapes for lights and cameras

+++
status: closed
priority: medium
kind: feature
labels: area:composer, effort:m
created: 2026-10-24T14:13:23Z
updated: 2026-10-24T14:50:29Z
closed: 2026-10-24T14:50:29Z
+++

Lights and cameras are invisible in the preview, so the user cannot see or click them. Draw debug shapes with MetalSprocketsAddOns' GraphicsContext3D / 3D canvas, as TransformGizmo does:
- directional light: arrow along -Z
- point light: small sphere or star, plus the range if it is finite
- spot light: cone from innerConeAngle and outerConeAngle
- camera: frustum from its projection

Draw the selected node highlighted. Add a Render settings toggle. Clicking a debug shape should select its node; mesh hit testing does not find these nodes.

- `2026-10-24T14:17:41Z`: Related: #132 (debug visualization modes in the renderer), #186 and #187 (adding lights and cameras; without these shapes they are invisible).
- `2026-10-24T14:18:20Z`: Related: #132 (debug visualization modes in the renderer), #186 and #187 (adding lights and cameras; without these shapes they are invisible).

---

## 189: Composer: app Settings window with a gizmo size option (large/small)

+++
status: closed
priority: low
kind: feature
labels: area:composer, effort:s
created: 2026-10-24T14:14:41Z
updated: 2026-10-24T14:52:21Z
closed: 2026-10-24T14:52:21Z
+++

Add a Settings scene (Composer > Settings…) for app-wide preferences stored with @AppStorage, not in documents.

First setting: transform gizmo size, Large or Small. EditorModel sets gizmo.worldSize from the scene bounds (#171). Apply a multiplier on top of that, or a screen size if TransformGizmo supports one.

Later settings could include default render settings for new documents.

- `2026-10-24T14:17:41Z`: Related: #190 (the CollaborationKit auth settings go in this Settings window).
- `2026-10-24T14:18:20Z`: Related: #190 (the CollaborationKit auth settings go in this Settings window).

---

## 190: Composer: AI assistant panel in the sidebar with CollaborationKit

+++
status: closed
priority: medium
kind: feature
labels: area:composer, effort:m
created: 2026-10-24T14:16:04Z
updated: 2026-10-24T15:19:41Z
closed: 2026-10-24T15:19:41Z
+++

Add CollaborationKit (github.com/schwa/CollaborationKit, local checkout at ~/Projects/Current/CollaborationKit) to the Composer:
- CollaborationChatView in the left sidebar, for example as a tab or a split under the scene tree.
- One ConversationStore / LLMSession per document.
- CollaborationSettingsView in the app Settings window (#189) for sign-in and model choice. Credentials go in KeychainCredentialStore and are shared through CollaborationCredentials in the environment.

Tools for the model are in a separate subtask.

- `2026-10-24T14:58:23Z`: Tried: added CollaborationKit 0.2.4 to SceneSprocketsComposerSupport, with an Assistant tab in the sidebar, a per-document ConversationStore and CollaborationSettingsView in Settings. Punting: SwiftPM cannot resolve the packages. CollaborationKit (0.2.4 and main) requires swift-syntax 602.x for its macros, and MetalSprockets requires swift-syntax 604.x. Unblocker: release a CollaborationKit that accepts swift-syntax 604 (for example from: "602.0.0" changed to "602.0.0"..<"605.0.0", or move to 604). Then this is mostly ready: the code was about 150 lines (AssistantPanel, settings tab, sidebar picker).

---

## 191: Composer: CollaborationKit tools to query and edit the scene

+++
status: closed
priority: medium
kind: feature
labels: area:composer, effort:l
depends: 190
created: 2026-10-24T14:16:04Z
updated: 2026-10-24T15:44:19Z
closed: 2026-10-24T15:44:19Z
+++

Subtask of #190. Add @CollaborationTools / @CollaborationTool methods so the model can read and change the scene:
- query: list nodes (tree, ids, labels, kinds), get a node's transform, content, material and bounds, get the selection and the environment
- edit: add shapes, lights and cameras, delete, rename, set the transform, reparent, select, set environment and background

Make edits through EditorModel so they can be undone and the UI refreshes. Batch the changes from one assistant turn into one undo group if possible.

- `2026-10-24T15:05:09Z`: Punting: depends on #190, which is blocked. CollaborationKit needs swift-syntax 602.x and MetalSprockets needs 604.x, so the package cannot be added. Unblocker: a CollaborationKit release that accepts swift-syntax 604; then do #190 and this. Planned shape: @CollaborationTools on a small EditorModel adapter. Query: list nodes as path, label and kind; get a node's transform, content and bounds; get the selection and environment. Edit: add shape, light or camera, delete, rename, set transform, select. All edits go through the existing undoable EditorModel methods.
- `2026-10-24T15:19:41Z`: Unblocked: CollaborationKit 0.2.5 accepts swift-syntax 604, and #190 is done.

---

## 192: Composer: lock nodes

+++
status: closed
priority: low
kind: feature
labels: area:composer, effort:m
created: 2026-10-24T14:16:05Z
updated: 2026-10-24T15:11:45Z
closed: 2026-10-24T15:11:45Z
+++

Add a lock toggle per node, in the tree row and the inspector. A locked node cannot be picked in the viewport, moved by the gizmo, or edited in the inspector. It can still be selected in the tree. Decide if the lock also applies to children. Save it as editor state (#185) or in the scene; probably editor state.

- `2026-10-24T14:17:41Z`: Related: #193 (hide/show). Show both toggles in the tree row.
- `2026-10-24T14:18:20Z`: Related: #193 (hide/show). Show both toggles in the tree row.

---

## 193: Composer: hide/show and enable/disable nodes

+++
status: closed
priority: low
kind: feature
labels: area:composer, effort:m
created: 2026-10-24T14:16:05Z
updated: 2026-10-24T15:12:57Z
closed: 2026-10-24T15:12:57Z
+++

Add an eye toggle in the tree row and the inspector to hide and show nodes, using SceneGraph.Node.isVisible, which the archive already saves. Hidden nodes are not drawn and not hit-tested; show them dimmed in the tree. Decide if 'inactive' (also stops actions, constraints, particles and physics) is a separate state from 'hidden', like Unity's SetActive compared to a renderer toggle. Make changes undoable.

- `2026-10-24T14:17:41Z`: Related: #192 (lock nodes).
- `2026-10-24T14:18:20Z`: Related: #192 (lock nodes).

---

## 194: Composer: Quick Look thumbnail extension that returns Preview.png

+++
status: closed
priority: low
kind: feature
labels: area:composer, effort:s
created: 2026-10-24T14:42:46Z
updated: 2026-10-24T15:49:29Z
closed: 2026-10-24T15:49:29Z
+++

Split from #175. Documents now contain Preview.png (DocumentPreview). Add a Quick Look thumbnail extension target (com.apple.quicklook.thumbnail, QLThumbnailProvider) that returns that PNG, so Finder icons show the scene. Needs a new Xcode target, which was not added in #175.

- `2026-10-24T15:49:29Z`: Added the SceneSprocketsThumbnail extension target (QLThumbnailProvider that draws Preview.png, aspect-fit). It builds, is embedded in the app and is sandboxed. No unit test: extension targets have no test target, and the code only reads the PNG with DocumentPreview.image (tested in #175) and draws it. Not checked at runtime: pluginkit -a did not register the DerivedData build, and qlmanage -t hung. To check: launch the built app once, then look at a saved .scenesprocketsd in Finder.

---

## 195: Debug views: PBR and Blinn-Phong material channels

+++
status: closed
priority: low
kind: feature
labels: area:renderer, effort:m
created: 2026-10-24T15:04:55Z
updated: 2026-10-24T15:52:21Z
closed: 2026-10-24T15:52:21Z
+++

Follow-up to #132. SceneGraphDebugMode covers geometry: shaded, normals, texture coordinates, UV checker, world position and wireframe. Material channels are not covered: base color, metallic, roughness, occlusion, emissive and others. MetalSprocketsPBR's PBRRenderer.debugView (PBRDebugView) already draws these for PBR. Pass a channel mode through SceneGraphRenderContext to PBRMaterialRenderer, and add a Blinn-Phong equivalent (diffuse, specular, shininess).

---

## 196: Composer: inactive nodes (pause actions, constraints, particles and physics)

+++
status: closed
priority: low
kind: feature
labels: area:composer, area:scenegraph, effort:m
created: 2026-10-24T15:12:57Z
updated: 2026-10-24T15:55:08Z
closed: 2026-10-24T15:55:08Z
+++

Split from #193. Hide/show (Node.isVisible) is done. A separate 'inactive' state, like Unity's SetActive, would also stop the subtree's actions, constraints, particles and physics, not just drawing. It needs a scene graph flag that advanceActions, applyConstraints, particles and SceneSprocketsPhysics respect. Decide whether inactive implies hidden.

---

## 197: Composer: Insert Model File… (glTF, USDZ, OBJ)

+++
status: closed
priority: medium
kind: feature
labels: area:composer, effort:m
created: 2026-10-24T15:15:29Z
updated: 2026-10-24T15:40:48Z
closed: 2026-10-24T15:40:48Z
+++

Add an Insert Model File… command (+ menu and Scene menu) that picks a file and adds its contents to the open scene under the selected node, or under the root when nothing is selected. Select the new subtree, and make it one undo step.

Loaders already exist in SceneSprocketsPBR: GLTFSceneGraph for .gltf/.glb, and ModelIOSceneGraph for the formats Model I/O reads (.usdz, .usd, .obj, .ply, .stl). Optionally scale or frame the result to fit the scene.

Saving: generated meshes are not saved yet (#158), and glTF by reference is #157. Until then, inserted meshes may be skipped with a warning when saving, so decide whether to block saving or warn. Related: #183 (explode imported glTF).

- `2026-10-24T15:35:19Z`: Related: #183 (explode), #157 (glTF by reference) and #158 (write generated meshes).

---

## 198: Composer: basic material editing in the inspector

+++
status: closed
priority: high
kind: feature
labels: area:composer, effort:m
created: 2026-10-24T15:15:46Z
updated: 2026-10-24T15:37:48Z
closed: 2026-10-24T15:37:48Z
+++

Mesh nodes show no material in the inspector, and new shapes always get a plain grey Blinn-Phong material. Add a Material section for mesh nodes:
- type picker: Blinn-Phong, PBR (and ShaderMaterial presets such as normals and rim, read-only)
- Blinn-Phong: diffuse, ambient and specular colors, shininess
- PBR: base color, metallic, roughness, emissive
- a few presets (plastic, metal, rubber, glass) as a quick start

Use ColorPicker with linear conversion, as SceneInspectorView's background color does. Edits are undoable and keep textures already on the material; editing textures is out of scope. For multi-material meshes, edit the material of each submesh.

---

## 199: Composer assistant: environment, reparenting and one undo step per turn

+++
status: closed
priority: low
kind: feature
labels: area:composer, effort:s
created: 2026-10-24T15:44:27Z
updated: 2026-10-24T16:34:30Z
closed: 2026-10-24T16:34:30Z
+++

Follow-up to #191. SceneTools does not cover these yet:
- get and set the environment and background (SceneGraph.Environment: background kind and color, map, intensity, rotation)
- reparent a node (needs an undoable EditorModel move)
- group everything the assistant changes in one turn into a single undo step (ConversationStore turn start and end, or snapshotProvider as Phosphor uses it for rollback)

- `2026-10-24T16:12:44Z`: Narrowed by triage: reparenting is in #202 (update parent) and one undo step per turn is #203. What is left here is the environment and background tools.
- `2026-10-24T16:27:43Z`: #202 added update(parent:) for reparenting (EditorModel.reparent, undoable). Only the environment and background tools are left here.

---

## 200: AI mode: batch repeated operations into one job

+++
status: closed
priority: medium
kind: enhancement
labels: area:composer, effort:s
created: 2026-10-24T15:47:44Z
updated: 2026-10-24T16:29:46Z
closed: 2026-10-24T16:29:46Z
+++

Requests like "make 8 spheres" currently run 8 separate make-node tool calls. AI mode needs a way to batch jobs (e.g. a count/array parameter or a batch tool) so repeated operations run as one call.

- `2026-10-24T16:12:44Z`: Depends on #202: batching is the create tool's count/array parameter there. Do #202 first.

---

## 201: AI mode: support selection-aware edits like "align the selected objects"

+++
status: closed
priority: medium
kind: feature
labels: area:composer, effort:l
created: 2026-10-24T15:48:37Z
updated: 2026-10-24T16:33:02Z
closed: 2026-10-24T16:33:02Z
+++

AI mode should handle requests that act on the current selection, e.g. "align the selected objects". Needs: (1) tools to read the app's UI selection, (2) tools to edit existing nodes (transforms etc.), not just create them.

- `2026-10-24T16:12:44Z`: The Composer has single selection only (EditorModel.selection is one node ID). 'Selected objects' needs multiple selection in the tree, the viewport (shift-click) and the gizmo first, then tools that read and set the selection set. Related: #202 (select tool).

---

## 202: AI mode: minimal composable tool set (query/select/create/update/delete)

+++
status: closed
priority: medium
kind: feature
labels: area:composer, effort:m
created: 2026-10-24T15:49:26Z
updated: 2026-10-24T16:27:43Z
closed: 2026-10-24T16:27:43Z
+++

Keep AI tools few and composable instead of one tool per operation. Proposed set:
- query: read scene graph + current selection (names, types, transforms, bounds)
- select: set selection by node IDs
- create: add nodes; supports count/array for batching (#200)
- update: set properties on one or more nodes (transform, material, name, parent, visibility)
- delete: remove nodes
The model composes these for align/distribute/grid/recolor etc. Add specialized helpers only if the model struggles with a common op. Related: #200, #201.

---

## 203: AI mode: each AI turn is a single undo step

+++
status: closed
priority: medium
kind: enhancement
labels: area:composer, effort:s
created: 2026-10-24T15:49:27Z
updated: 2026-10-24T16:24:36Z
closed: 2026-10-24T16:24:36Z
+++

All edits made by one AI response should be grouped into a single undo action, so one Undo reverts the whole request (e.g. "make 8 spheres" or "align selected"). Related: #200.

- `2026-10-24T16:12:44Z`: Overlaps #199 (third point), which now points here.

---

## 204: Composer: crash when saving on quit (MainActor.assumeIsolated in snapshot)

+++
status: closed
priority: critical
kind: bug
labels: area:composer, area:document, effort:s
created: 2026-10-24T16:07:51Z
updated: 2026-10-24T16:17:25Z
closed: 2026-10-24T16:17:25Z
+++

Quitting with unsaved changes crashes with EXC_BREAKPOINT in dispatch_assert_queue, from ComposerDocument.snapshot(contentType:) at ComposerDocument.swift:70.

Cause: snapshot calls MainActor.assumeIsolated to write editor.json (#185) and Preview.png (#175). That assumes SwiftUI always takes the snapshot on the main thread, which is wrong. When saving on quit, AppKit runs -[NSDocument writeSafelyToURL:...] on a background queue (com.apple.root.default-qos), and ReferenceFileDocumentBox.snapshotForSerialization calls snapshot there. The main thread is blocked meanwhile in NSDocument _waitForUserInteractionUnblocking, so hopping to the main actor synchronously would deadlock.

Note: the scene archive write in the same function also reads the live scene graph off the main thread. The comment 'on the main actor' is wrong in this path.

Possible fix: capture what the save needs on the main actor ahead of time, and keep snapshot free of main-actor access. For example, update a stored editor state and a rendered preview image when the document changes or on the save action. Or render the preview on a background-safe path (DocumentPreview uses Metal only, plus SceneGraph reads). Regression test: call snapshot(contentType:) from a detached task or background queue and check that it returns.

---

## 205: Composer: multiple selection follow-ups (gizmo, inspector, saving)

+++
status: closed
priority: low
kind: enhancement
labels: area:composer, effort:m
created: 2026-10-24T16:33:01Z
updated: 2026-10-24T17:31:12Z
closed: 2026-10-24T17:31:12Z
+++

Follow-up to #201. Multiple selection works in the tree (Cmd and Shift click), in the viewport (Shift-click), for outlines, Delete and the assistant tools. Still single-node:
- the gizmo moves only the primary selection; it should move all selected nodes around a shared pivot
- the inspector shows only the primary node; it could edit shared fields (visibility, material color) for all of them
- editor.json saves only the primary selection (selectionPath); save all as paths

---

## 206: Composer: inserting a .gltf fails in the sandbox (external .bin), and the warning alert overflows the screen

+++
status: closed
priority: high
kind: bug
labels: area:composer, effort:m
created: 2026-10-24T16:51:08Z
updated: 2026-10-24T17:15:29Z
closed: 2026-10-24T17:15:29Z
+++

Insert Model File… on a .gltf with an external buffer (gltf-research-scenes/scenes/glass-of-water/gltf/glass_of_water.gltf) loads none of its meshes. Every primitive is skipped with: NSCocoaErrorDomain 257 'The file glass_of_water.bin couldn't be opened because you don't have permission to view it' (NSPOSIXErrorDomain 1, Operation not permitted). Screenshot: ~/Desktop/Screenshot 2026-10-24 at 12.50.15@2x.png.

Cause: the app is sandboxed (ENABLE_USER_SELECTED_FILES = readonly). The file importer grants access only to the chosen .gltf, not to the .bin and textures next to it. .glb works because it is one file.

Fix options:
- ask for the folder: when a .gltf refers to files outside its own bytes, show an open panel for its folder (or let the importer pick folders) and read within that security scope
- declare the sibling types as related items (NSIsRelatedItemType in CFBundleDocumentTypes) and open them through NSFileCoordinator with a file presenter (primaryPresentedItemURL); Apple's documented approach for sidecar files
- or copy the .gltf and its referenced files with a folder-scoped grant

Second problem in the same screenshot: the alert shows every warning in full, one per primitive with the whole NSError description, so it is taller than the screen and the OK button is off-screen. Show a summary instead: one line per distinct problem with a count (for example '17 meshes skipped: no permission to read glass_of_water.bin'), cap the list, and log the full text.

- `2026-10-24T17:04:01Z`: Related: #197 (Insert Model File).
- `2026-10-24T17:15:29Z`: Fixed the way the MetalSprocketsGLTF GLTFViewer demo does it: a .gltf whose buffers or images are separate files (ModelFile.needsFolderAccess) gets a second folder importer that opens in its folder, then loads with the folder's security scope. The alert now summarizes warnings (InsertWarnings), and the full text goes to the log. No unit test for the sandbox grant itself: tests do not run in the App Sandbox. The detection, folder check and summary are tested. Please check by inserting glass_of_water.gltf in the app.

---

## 207: Composer: top-level Default Camera and Default Lighting rows in the scene tree

+++
status: closed
priority: medium
kind: feature
labels: area:composer, effort:m
created: 2026-10-24T16:53:27Z
updated: 2026-10-24T17:24:42Z
closed: 2026-10-24T17:24:42Z
+++

The scene tree has a top-level Scene row next to the root (scene settings). Add two more top-level rows: Default Camera and Default Lighting. They are editor objects, not nodes in the scene graph.

- Default Camera: the editor camera (EditorModel.camera, RenderSettings field of view and clip planes). Selecting it shows those settings in the inspector, and could also show the camera's transform and a 'Frame All' button. Today they are split between the Render tab and camera control.
- Default Lighting: the light added at the camera when the scene has no lights (RenderSettings.usesDefaultLighting, SceneView .autoenablesDefaultLighting). Selecting it shows the on/off toggle and, if added, its intensity and color. It should say whether it is active (it turns off as soon as the scene has a light).

Selection: extend SceneTreeView's Item enum (scene, node) with defaultCamera and defaultLighting, and make NodeInspectorView switch on it. Decide whether these settings leave the Render tab or appear in both places. Saved in editor.json like the other render settings.

- `2026-10-24T16:54:07Z`: Decided: move the camera and default lighting settings out of the Render tab. They live only in the Default Camera and Default Lighting inspectors.

---

## 208: Composer: edit every PBR material parameter in the inspector

+++
status: closed
priority: medium
kind: feature
labels: area:composer, effort:m
created: 2026-10-24T16:56:05Z
updated: 2026-10-24T17:21:11Z
closed: 2026-10-24T17:21:11Z
+++

The Material section (#198) edits only base color, metallic, roughness and emissive. Expose every PBRMaterialUniforms value (MetalSprocketsPBR PBRShaderTypes.h), grouped in disclosure groups so the common ones stay on top:
- Base: base color with alpha, metallic, roughness, emissive color and emissiveStrength, unlit
- Alpha: alphaMode (opaque, mask, blend) and alphaCutoff; doubleSided
- Maps: normalScale, occlusionStrength (only matter with textures)
- Transmission and volume: transmissionFactor, thicknessFactor, attenuationDistance (infinity toggle), attenuationColor, ior, dispersion, volumeScatter, multiscatterColorFactor
- Diffuse transmission: diffuseTransmissionFactor, diffuseTransmissionColorFactor
- Specular: specularFactor, specularColorFactor
- Clearcoat: clearcoatFactor, clearcoatRoughnessFactor, clearcoatNormalScale
- Sheen: sheenColorFactor, sheenRoughnessFactor
- Iridescence: iridescenceFactor, iridescenceIor, iridescenceThicknessMinimum and Maximum (nm)
- Anisotropy: anisotropyStrength, anisotropyRotation (degrees in the UI)
- Other: retroreflectionFactor; specularGlossiness and glossinessFactor (legacy KHR_materials_pbrSpecularGlossiness)
Skip internal values: hasTangents, hasNormals, isPointOrLine and the texture slots.

Use EditorModel.editedPBR so edits stay undoable and keep textures. Sliders need ranges from the glTF extension specs. Changing alphaMode or doubleSided may change PBRMaterial.renderState and batching. The assistant's update tool (#202) could take the same fields later. Scene archives already save uniforms field by field (#163).

- `2026-10-24T17:04:01Z`: Related: #198 (basic material editing).

---

## 209: Composer: light inspector

+++
status: closed
priority: medium
kind: feature
labels: area:composer, effort:s
created: 2026-10-24T17:47:53Z
updated: 2026-10-24T17:53:00Z
closed: 2026-10-24T17:53:00Z
+++

Selecting a light node shows only Node and Transform, plus spot cone angles for spot lights. Add a Light section that edits every Light field: type (directional, point, spot), color (linear, ColorPicker), intensity, range (with an infinite toggle; point and spot only), and inner and outer cone angles (spot only, keep the existing AngleEditor). Also show the light's categoryBitMask if lights use one. Edits go through EditorModel.setLight, so they stay undoable. Inner cone must stay at or below outer. Disabled when the node is locked. Possibly add 'casts shadows' if SceneGraphShadows gets per-light settings (#88).

---

## 210: Composer: Drop to Floor command

+++
status: closed
priority: medium
kind: feature
labels: area:composer, effort:s
created: 2026-10-24T17:47:53Z
updated: 2026-10-24T17:56:01Z
closed: 2026-10-24T17:56:01Z
+++

Add a 'Drop to Floor' command (Scene menu, node context menu, maybe a shortcut) that moves each selected node down or up so the bottom of its world bounds sits at y = 0. Keep x and z. Use SceneGraph.worldBounds(of:) and adjust the local translation through the parent's world transform, so nested and rotated nodes land correctly. Apply it to every selected, unlocked node in one undo step (EditorModel.editSelection). Skip nodes without bounds (empty nodes, lights, cameras). Optional later: drop onto the nearest mesh below with a downward hit test instead of y = 0. Also expose it to the assistant (an update option or its own tool).

---

## 211: Composer: show bounding boxes

+++
status: closed
priority: low
kind: feature
labels: area:composer, effort:s
created: 2026-10-24T17:47:54Z
updated: 2026-10-24T17:58:33Z
closed: 2026-10-24T17:58:33Z
+++

Add a Render settings toggle 'Bounding Boxes' that draws world-space bounding boxes as wireframe boxes: for the selected nodes (always, or with the toggle), and optionally for every mesh node. Draw with MetalSprocketsAddOns GraphicsContext3D in the scene pass decorations, as DebugShapes does (#188). Use SceneGraph.worldBounds(of:); hidden or inactive nodes have none. Selected boxes in the accent color, others faint. Saved in editor.json with the other render settings.

- `2026-10-24T17:50:16Z`: Related: #188 (DebugShapes draws the same way).

---

## 212: SceneGraph.flattened() mutates an observed property, crashing SwiftUI when statistics are shown

+++
status: closed
priority: high
kind: bug
labels: area:scenegraph, area:ui, effort:xs
created: 2026-10-24T18:07:22Z
updated: 2026-10-24T18:35:44Z
closed: 2026-10-24T18:35:44Z
+++

Composer crashed with 'AttributeGraph precondition failure: setting value during update' when the Statistics overlay was on.

Stack: SceneView.body, the statistics TimelineView closure (SceneView.swift:237), then SceneGraph.statistics (Queries.swift:22), then SceneGraph.flattened(initialTransform:), then SceneGraph.traversalCount.modify, then ObservationRegistrar.willSet, then GraphHost.flushTransactions, then AG precondition_failure.

Cause: SceneGraph is @Observable, and traversalCount (SceneGraph.swift:204, incremented at :213) is a tracked stored property. flattened() bumps it on every traversal, so any SwiftUI view that reads statistics or flattens the graph during a view update writes an observed property mid-update. SwiftUI forbids that.

Fix: mark traversalCount @ObservationIgnored. It is a diagnostics counter, not view state. Check for other bookkeeping properties on SceneGraph or Node that change while being read (caches, revision counters touched from getters) and do the same.

Regression test: read sceneGraph.statistics inside withObservationTracking and check onChange does not fire. Better, observe the graph and call flattened() and check no change is reported.

The other log lines (DetachedSignatures, ViewBridge error 18, NSColorPicker pasteboard, SmartNameSuggestions 'no importer for io.schwa.scenesprockets-document') look like system noise and are unrelated.

---

## 213: Composer: Insert Model File for a .gltf should explain and offer to pick the resource folder

+++
status: closed
priority: high
kind: bug
labels: area:composer, effort:s
created: 2026-10-24T18:29:52Z
updated: 2026-10-24T18:39:44Z
closed: 2026-10-24T18:39:44Z
+++

Follow-up to #206. Picking a .gltf whose buffers and images are separate files gives no clue why its resources did not load. #206 sets isChoosingFolder = true right after the first file importer returns, to show a second, folder-only importer. In practice the user sees nothing useful. My guess, unverified: the second importer does not appear because it is presented while the first one is still dismissing. The insert then never happens, or happens without its resources.

Wanted: right after the .gltf is picked, show an alert:
- title: 'Allow Access to the Model's Folder'
- message: '<file> loads <n> other files (buffers, textures) from its folder. macOS only lets the app read them if you choose that folder.'
- buttons: 'Choose Folder…' (opens the folder importer in the file's folder, as now) and 'Cancel'
On Cancel, either insert nothing, or insert with the missing resources and say clearly what was skipped. Choose one; skipping the insert is simpler and less surprising.

Also: if the folder importer is cancelled or the wrong folder is chosen, say so in the alert instead of failing silently. Present the folder importer from the alert's button action, not the first importer's completion, so it cannot be swallowed. Count the referenced files with the same JSON scan as ModelFile.needsFolderAccess, so the message can give the number.

- `2026-10-24T18:32:38Z`: Related: #206 (folder access).
- `2026-10-24T18:39:44Z`: Done: after picking a .gltf with separate files, an alert ('Allow Access to the Model's Folder') says how many files it loads. Choose Folder… opens the folder importer from the alert's button. Cancel, a cancelled panel and a wrong folder each give a clear message, and nothing is inserted. Tested: ModelFile.externalFiles and the alert texts. The alert and importer sequence is UI and untested; please try it with glass_of_water.gltf. Unverified: whether SwiftUI calls the folder importer's completion on cancel. The cancel message is checked a turn later to cover both orders.

---

## 214: Gizmo and overlays flicker: probably a Metal 4 synchronization problem (barriers)

+++
status: closed
priority: high
kind: bug
labels: area:renderer, area:ui, effort:m
created: 2026-10-24T18:30:46Z
updated: 2026-10-25T01:00:44Z
closed: 2026-10-25T01:00:44Z
+++

The transform gizmo started flickering in the Composer. Likely a Metal 4 hazard: Metal 4 does not track resource hazards or order passes, so every read-after-write between passes, and between frames, needs an explicit barrier. Not confirmed yet; needs a GPU capture of a bad frame. Ruled out so far: GraphicsContext3DRenderPipeline makes new buffers instead of rewriting them, and ParameterSet retains (makes resident) bound buffers per submission (ParameterSet.swift:244). Uniforms are bound by value.

Per-frame pass order in SceneView: shadow and post passes (compute), then the scene pass (meshes plus decorations: grid, axes, light/camera shapes #188, bounding boxes #211, all GraphicsContext3D or mesh-shader draws), then the overlay hook (SelectionOutline: JumpFloodOutlinePipeline, compute passes over the scene depth, then compositing into the drawable), then ManipulatorOverlayPass (gizmo, mesh shaders, loads drawable color).

Things to check:
1. ManipulatorOverlayPass (SceneViewManipulator.swift:93) has QueueBarrier(after: [.fragment, .dispatch], before: .fragment). The gizmo strokes are mesh-shader draws (object and mesh stages) and the fills are vertex draws. Do color attachment loads, or anything before .fragment, need covering? Should 'before' include .vertex, .object and .mesh?
2. Selection outline to manipulator: JumpFloodOutlinePipeline ends with .barrierAfterPass(after: .dispatch, beforeQueueStages: [.fragment]). Check that the composite into the drawable is fully ordered before the manipulator's load. A blit or render stage might be missing from 'after'.
3. Across frames: when an overlay is set, the scene depth texture is .private and stored (SceneView: metalDepthStencilStorageMode(needsPostPasses || overlay != nil ? .private : .memoryless)). The same depth texture is reused every frame, so frame N+1's scene pass may clear and write it while frame N's outline compute still reads it. Metal 4 does not order separate command buffers on one texture. Needs a barrier or fence at frame start, or a depth texture per frame in flight. The same applies to any other persistent textures: shadow maps, the SelectionOutline jump-flood textures (kept between frames), post-processing targets.
4. Scene-pass decorations draw with depthCompare .always; check none of them read a texture written earlier in the frame without a barrier.
5. Do MetalSprockets' MeshRenderPipeline stages count in QueueBarrier's stage sets (MTLStages .object and .mesh)?

How to confirm: capture a flickering frame (using-gpucapture) and look at the Manipulator pass inputs. Also try with the selection outline off, then with Lights and Cameras off and Bounding Boxes set to None, to see which overlay is involved. Turn on Metal API validation and the Metal 4 shader validation hazard checks if available.

Probably belongs partly in MetalSprockets: a missing frame-to-frame barrier for persistent attachments in RenderView. Move or split the issue once the cause is known.

\- `2026-10-24T18:42:53Z`: Found and fixed two missing barriers by reading the code; no GPU capture yet.
1. The scene pass waited only for dispatch before clearing the depth texture shared by all frames in flight. The previous frame's selection outline and manipulator passes use that depth attachment in the fragment stage, so a new frame could clear depth while the gizmo was still depth-testing. That is gizmo flicker; it applies whenever depth is stored, and the Composer always stores it because it sets an overlay. The barrier now waits for [.dispatch, .fragment].
2. The Selection Mask pass had no barrier while clearing and writing the mask texture, which is kept between frames and still read by the previous frame's jump flood (dispatch) and outline (fragment). That is outline flicker. Added QueueBarrier(after: [.dispatch, .fragment], before: .fragment).
Checked and looked fine: the manipulator pass barrier (its gizmo geometry is CPU-written buffers, made resident per submission); jump flood's own barriers (its first one waits for vertex, fragment, dispatch and blit, and the seeds texture is covered); the outline pass ordering after jump flood.
Leaving open until you confirm the flicker is gone. If it is not, a capture of a bad frame (using-gpucapture) is next. Unverified: whether MTLStageFragment covers attachment load and store actions in Metal 4. If not, those barriers may need more stages.

\- `2026-10-24T21:23:27Z`: GPU capture analysis (~/Desktop/SceneSprocketsComposer.gputrace, 5 frames, M5 Max). The capture includes the a83c9a8c barriers. Per frame: Shadow Casters x7, PBR Transmission Scene, Transmission Mipmaps, scene pass, Selection Mask, JumpFlood, Selection Outline, Manipulator. Barriers decoded:
- scene pass: after dispatch+fragment before vertex+fragment
- Selection Mask: after dispatch+fragment before fragment
- JumpFlood: after vertex+fragment+dispatch+blit before dispatch, ends with dispatch to fragment
- Selection Outline: covered by JumpFlood's end barrier
- Manipulator: after dispatch+fragment before fragment
Shadow Casters have no start barrier, but shadow maps are per submission (depthTexture(forSubmission:)), so frames cannot collide there.
Replayed images: the Manipulator output is pixel-identical in all 5 frames and the gizmo draws correctly. Replay serializes the GPU work, so a timing hazard would not show in it anyway.
No remaining missing barrier found. Open questions: does the flicker still happen with this build? If so, when (always, on hover highlight, while dragging, when toggling overlays)? Next suspects are CPU-side: frames where manipulatorOverlay returns nil (viewport nil, or overlay(viewport:) throws, which is swallowed by try?), or @MSState being matched to the wrong GraphicsContext3DRenderPipeline when the decorations (DebugShapes, BoundingBoxes) appear or disappear and shift element positions.

- `2026-10-25T01:00:39Z`: User confirmed the flicker no longer reproduces. Likely fixed by the barriers added in a83c9a8c; root cause not separately confirmed.

---

## 215: Composer: frame rate drops sharply while dragging

+++
status: closed
priority: high
kind: bug
labels: area:composer, area:ui, effort:m
created: 2026-10-24T18:31:12Z
updated: 2026-10-24T22:13:29Z
closed: 2026-10-24T22:13:29Z
+++

The frame rate drops a lot while dragging, at least with the gizmo; camera orbit not checked yet. Cause not measured yet. Profile first (Instruments Time Profiler plus SwiftUI, and the Frame Timing overlay's CPU phases) before changing anything.

Suspects from the code, unverified:
- every gizmo onChange bumps EditorModel.transformRevision, which every inspector, tree row and helper reads (localTRS, isVisible, isHidden, materials...), so most of the UI re-evaluates each frame of the drag
- ComposerView has .onChange(of: model.editorState) (#204), and editorState is computed: selectedNodes and lockedPaths each walk the whole graph (nodesWithWorldTransforms), plus path lookups. It runs on every body evaluation and then copies the state into the document under a lock
- DebugShapes, BoundingBoxes and the selection outline rebuild their GraphicsContext3D geometry or jump-flood passes every frame while things move
- multi-selection drags (#205) set worldTransform on companions every change, and each set walks parents
- ScenePreviewView recreates the decorations and overlay closures every body pass
- statistics (if on) flatten the whole graph every 0.5 s (#212)

Fix direction: keep drag updates out of SwiftUI's view graph (separate the drag revision from the observed transformRevision, or throttle UI refresh during a drag), make editorState cheap or update it only on drag end, and cache geometry that does not change. Add a benchmark: N nodes, a simulated gizmo drag for M frames, measure main-thread time.

- `2026-10-24T18:32:38Z`: Related: #212 (statistics flatten the graph) and #214 (overlays rebuilt every frame).
- `2026-10-24T18:44:45Z`: Measured the model-side work of one drag frame (DragPerformanceTests.dragFrameCosts; debug build, 500 boxes, 3 selected), in ms per call: continueGizmoDrag 0.005, editorState 1.36 (ComposerView recomputes it on every body pass via onChange(of: model.editorState)), selectedNodes 0.28, isHidden x500 0.11, DebugShapes 0.008, bounding boxes All 1.18, statistics 0.22. About 3 ms in total, so it does not explain a precipitous drop. The likely cost is SwiftUI: every drag step bumps transformRevision, which the tree rows (isHidden, isVisible, lock), the inspector and the decorations closures all read, so the whole sidebar List and inspector re-render every frame. That needs an Instruments trace to confirm. Punting until then. Unblocker: an Instruments trace (SwiftUI and Time Profiler templates) of a 5-second gizmo drag in a scene of about 100 nodes, or permission to change transformRevision into a separate drag counter that only the inspector's transform fields read. Also worth doing anyway: make editorState cheaper (1.4 ms per body pass).
- `2026-10-24T22:02:37Z`: Related: the new issue on closure-based Binding(get:set:) defeating diffing. The tree's List(selection:) and SceneView's camera binding are the likely hot spots.
- `2026-10-24T22:13:29Z`: Confirmed fixed by the user after ed10afff (#223): the tree List's closure selection binding and the rows' dependency on transformRevision were the cause. #224 has the remaining, smaller re-render sources.

---

## 216: Assistant batching isn't happening

+++
status: closed
priority: medium
kind: bug
labels: area:composer, effort:s
created: 2026-10-24T18:34:15Z
updated: 2026-10-24T19:00:06Z
closed: 2026-10-24T19:00:06Z
+++

- `2026-10-24T18:51:13Z`: Triage reading: the model still makes repeated single create and update calls (for example 8 creates) instead of create(count:) or translations / update(translations:), which exist since #200. Likely fix: say so in the tool descriptions and the system prompt (#218); maybe also accept per-node labels and colors.

---

## 217: Telling assistant to make models into glass doesn't work

+++
status: closed
priority: medium
kind: bug
labels: area:composer, effort:s
created: 2026-10-24T18:34:16Z
updated: 2026-10-24T19:08:24Z
closed: 2026-10-24T19:08:24Z
+++

- `2026-10-24T18:51:13Z`: Triage reading: the assistant cannot set transmission or the glass preset. update and setMaterial only take color, metallic and roughness, and MaterialPreset.glass is not reachable from the tools. Fix: a material preset option (plastic, metal, rubber, glass) and transmission and ior fields on update.

---

## 218: Expand the assistant system prompt

+++
status: closed
priority: medium
kind: enhancement
labels: area:composer, effort:s
created: 2026-10-24T18:35:54Z
updated: 2026-10-24T19:12:31Z
closed: 2026-10-24T19:12:31Z
+++

AssistantPanel.systemPrompt (SceneSprocketsComposerSupport/AssistantPanel.swift) is short. Expand it to cover:

- The assistant's skills/tools and when to use each.
- Lighting and shadows: how to light a scene well and use shadows.
- Use the "drop to floor" feature when it makes sense, so models don't clip through the floor.
- When creating many models, spread them out; don't stack them all at the origin.
- Aim for creative, good-looking scenes (composition, color, materials).
- Prefer PBR materials over other shaders.

Related: #216 (batching), #217 (glass materials).

---

## 219: Add File > Import menu for models

+++
status: closed
priority: medium
kind: feature
labels: area:composer, effort:xs
created: 2026-10-24T18:37:07Z
updated: 2026-10-24T19:19:01Z
closed: 2026-10-24T19:19:01Z
+++

Add an Import item to the File menu that imports glTF/GLB and other model formats into the open scene.

---

## 220: Add right-click context menu to the main view

+++
status: closed
priority: medium
kind: feature
labels: area:composer, effort:s
created: 2026-10-24T18:37:26Z
updated: 2026-10-24T19:24:46Z
closed: 2026-10-24T19:24:46Z
+++

- `2026-10-24T18:51:13Z`: Triage reading: right-clicking in the 3D view should open a context menu for the node under the pointer (selecting it first): Drop to Floor, Hide, Lock, Delete, Frame; and Add when clicking empty space.

---

## 221: Group nodes

+++
status: closed
priority: medium
kind: feature
labels: area:composer, effort:m
created: 2026-10-24T18:37:26Z
updated: 2026-10-24T19:28:42Z
closed: 2026-10-24T19:28:42Z
+++

- `2026-10-24T18:51:13Z`: Triage reading: Group (Cmd-G) wraps the selected nodes in a new empty parent at their common parent, keeping world transforms; Ungroup (Shift-Cmd-G) moves the children up and removes the empty group. Undoable.

---

## 222: Reorder nodes

+++
status: closed
priority: medium
kind: feature
labels: area:composer, effort:m
created: 2026-10-24T18:37:27Z
updated: 2026-10-24T19:40:01Z
closed: 2026-10-24T19:40:01Z
+++

- `2026-10-24T18:51:13Z`: Triage reading: drag rows in the scene tree to reorder siblings and to reparent, through EditorModel.reparent with an index (undoable, cycles refused, world transform kept). Maybe also Move Up/Down commands.

---

## 223: Composer: closure-based Binding(get:set:) defeats SwiftUI diffing; views re-render every update

+++
status: closed
priority: high
kind: bug
labels: area:composer, area:ui, effort:m
created: 2026-10-24T22:02:37Z
updated: 2026-10-24T22:11:12Z
closed: 2026-10-24T22:11:12Z
+++

Binding(get:set:) holds closures, which SwiftUI cannot compare. A child view that receives one is always seen as changed, so its body re-runs (and usually its children's) on every parent update. The Composer has 34 of them.

Per file, and whether it is likely hot during a drag:
- MaterialSection.swift: 9, yes (the inspector re-renders on transformRevision)
- NodeInspectorView.swift: 7, yes (name; visible, active and locked toggles; transform fields via trs and component and eulerDegrees)
- SceneInspectorView.swift: 6, no (only with nothing selected)
- MultipleSelectionSection.swift: 4, yes with several nodes selected
- LightSection.swift: 4, yes when a light is selected
- ComposerView.swift: 2, alert presentation only
- SceneTreeView.swift: 1, HOT: List(selection: listSelection) gets a new closure binding every body pass, and every row also reads transformRevision (isHidden, isVisible, isLocked), so the whole tree likely re-runs every drag frame
- ScenePreviewView.swift: 1, HOT: SceneView(cameraMatrix: Binding(get: { model.camera.matrix }, set: ...)). The decorations and overlay closures passed to SceneView likewise make SceneView's body (and RenderView setup) re-run on every model change

Fix direction:
- Bind directly to stored model properties with @Bindable key paths (.camera.matrix; a stored list selection set synced with selectedIDs) instead of computed closure bindings. Key-path bindings compare equal.
- Keep unavoidable conversion bindings (degrees, colors, Euler angles, per-component vectors) inside small leaf views, so only the leaf re-runs.
- For SceneView: let its closure parameters be stable (an Equatable wrapper keyed on settings and selection), or move decorations and overlay into objects with identity.
- Together with splitting transformRevision (#215), so rows and toggles stop depending on drag steps.

Measure before and after with the SwiftUI instrument (body update counts during a gizmo drag) and DragPerformanceTests. Not verified yet; found by code inspection while investigating #215.

- `2026-10-24T22:11:12Z`: Fixed the hot spots: the tree's List selection is a key-path binding (EditorModel.treeSelection), SceneView's camera binding is a key path (viewCameraMatrix), and tree rows and the Default Lighting row read visibilityRevision, so a drag step no longer reaches them (tested with withObservationTracking). The rest (inspector leaf views, SceneView's closures) is in a follow-up issue.

---

## 224: Composer: remaining closure bindings: inspector leaf views and SceneView's decorations and overlay closures

+++
status: closed
priority: medium
kind: enhancement
labels: area:composer, area:ui, effort:m
created: 2026-10-24T22:11:12Z
updated: 2026-10-25T00:08:04Z
closed: 2026-10-25T00:08:04Z
+++

Follow-up to #223, which fixed the hot spots: the tree's List selection is now $model.treeSelection, SceneView's camera is $model.viewCameraMatrix, and tree rows read visibilityRevision instead of transformRevision.
Left:
- The inspector's Binding(get:set:) conversions (NodeInspectorView trs, component and eulerDegrees; MaterialSection; LightSection; MultipleSelectionSection). Move each into a small leaf view that takes the node and model and builds its binding inside, so only the leaf re-runs. The inspector must update during a drag anyway, so this matters less.
- SceneView's decorations and overlay parameters are closures created in ScenePreviewView's body, so SceneView never compares equal and its body re-runs on every model change. Options: Equatable wrapper values keyed on what they capture (settings, selected ids, revisions), or overlay and decoration objects with identity held by the model.
Measure with the SwiftUI instrument during a drag.

- `2026-10-24T23:49:33Z`: House-rules review adds to this issue: SceneInspectorView has 6 closure bindings (background, color, blur, rotation) and ComposerView has 2 alert isPresented bindings. Use .alert(_:isPresented:presenting:) or item-based alerts. Approach for the inspectors: writable computed properties on EditorModel (for example selectedLight, selectedMaterial(at:)), projected with Binding($model.optional) and key paths, instead of the binding(_:), trs, component and eulerDegrees helpers. Hiding a closure binding in a helper does not make it stable.
- `2026-10-24T23:51:39Z`: Related: #231 (SceneView's camera binding; this issue covers its decorations and overlay closures) and #233 (struct extraction, which can carry the leaf-binding work).
- `2026-10-25T00:08:04Z`: Fixed the inspector and alert bindings. All Binding(get:set:) uses in the Composer are gone. New InspectorProperties.swift adds writable properties and subscripts on EditorModel (selected node, light, multiple selection, materials, environment with an undo action name) and on value types (linearColor, [double:], rotationDegrees, Light cones, isPresent), projected with $model and key paths. The SceneView decorations, overlay and onTapAt closures are a library API design question, split out to #235. The 'measure with the SwiftUI instrument' step was not done. Tests: inspectorPropertiesEditTheSelection, lightConePropertiesKeepInnerInsideOuter.

---

## 225: Composer: option to hide individual axis lines (the green Y line)

+++
status: closed
priority: low
kind: enhancement
labels: area:composer, effort:xs
created: 2026-10-24T22:18:31Z
updated: 2026-10-24T22:26:57Z
closed: 2026-10-24T22:26:57Z
+++

The Y axis line (green) runs straight up through the scene and gets in the way. Add per-axis toggles in Render > Show (X, Y, Z, or a 'Ground Axes Only' option that hides Y), saved in editor.json.
Depends on MetalSprocketsAddOns 'AxisLinesRenderPipeline: choose which axes to draw'. Until then it can pass yAxisColor with alpha 0, because the shader discards alpha-0 fragments, from RenderSettings.decorations.

---

## 226: Composer: show bounding box min, max and size in the inspector

+++
status: closed
priority: low
kind: enhancement
labels: area:composer, effort:xs
created: 2026-10-24T22:22:44Z
updated: 2026-10-25T00:12:42Z
closed: 2026-10-25T00:12:42Z
+++

Selecting a node shows no size information. Add a Bounds section (or rows under Transform) with world-space min [x, y, z], max [x, y, z] and size (max - min), from SceneGraph.worldBounds(of:); also the center. Read-only, with 3 decimals. 'None' for nodes without bounds (empty, light, camera, hidden or inactive). With several nodes selected (#205), show the combined bounds. Must refresh while dragging, so it reads transformRevision; keep it in its own leaf view so it does not make the rest of the inspector depend on drags (#223, #224). Optionally also local-space bounds (Node.subtreeBounds).

---

## 227: ComposerDocument.snapshot reads and renders the live scene graph off the main thread

+++
status: closed
priority: high
kind: bug
labels: area:composer, area:document, effort:m
created: 2026-10-24T22:32:50Z
updated: 2026-10-25T00:41:38Z
closed: 2026-10-25T00:41:38Z
+++

From a concurrency review. ComposerDocument is @unchecked Sendable, and snapshot(contentType:) runs on a background queue when saving on quit (#204). There it encodes sceneGraph (an @Observable class the main actor mutates) with SceneArchive, and renders it with DocumentPreview. It is safe today only because AppKit blocks the main thread during that save; the types do not guarantee it, and other save paths (autosave, Save As while editing) are unverified.
Fix: capture an immutable snapshot on the main actor whenever an undoable edit lands, or right before saving (the encoded bundle data and textures plus the preview PNG), behind the existing lock pattern used for the editor state (updateEditorState). snapshot then only builds the FileWrapper from that capture and never touches the live graph. This needs SceneArchive to encode to data or a temporary directory on the main actor.
Test: change the scene, call snapshot from a detached task while the main actor keeps mutating the graph; with Thread Sanitizer, no race is reported and the saved scene matches the captured state.

\- `2026-10-24T23:51:40Z`: Related: #232 (editor state copied on every body pass).
\- `2026-10-25T00:01:03Z`: Punted (auto-issue-fixer). Investigated: snapshot builds the whole bundle (SceneArchive.write to a temp dir, including copied model files and textures) and renders Preview.png on the GPU. A capture taken on the main actor therefore costs a full save plus a render. The quit-save path calls snapshot off-main with the main thread blocked (#204), so snapshot cannot hop to the main actor without deadlocking, and SwiftUI has no clean 'about to save' hook to capture just before. Options:
(a) Capture the full bundle and preview on the main actor after each undo group closes, coalesced to once per runloop turn. Safe and simple, but every edit pays a save plus a render, which is slow for big glTF scenes.
(b) Build live when snapshot runs on the main thread (normal Save and autosave). Use the last capture from (a) only off-main, so captures are needed only when an app quit might happen; still per-edit cost unless lazily dirtied.
(c) Capture only the cheap parts (encoded scene JSON plus editor state) per edit, and copy model files and textures and render the preview in snapshot from immutable inputs. Needs SceneArchive split into encode on main and write files anywhere, plus a preview built from a copied graph.
Unblocker: which trade-off do you want? I suggest (c), it's the most work but has no per-edit GPU cost.

- `2026-10-25T00:33:42Z`: User chose option (c): capture the cheap parts after each edit, then write files and the preview at save time. Done together with #238.

---

## 228: AnimatedMaterial is @unchecked Sendable mutable state without a lock

+++
status: closed
priority: medium
kind: bug
labels: area:scenegraph, area:assets, effort:s
created: 2026-10-24T22:32:50Z
updated: 2026-10-25T00:03:41Z
closed: 2026-10-25T00:03:41Z
+++

From a concurrency review. SceneSprocketsPBR/GLTFSceneGraph.swift:387: AnimatedMaterial has 'var state' and is mutated from AnimationClip.Property.set, which writes state and material.uniforms. Property is Sendable with @Sendable get and set closures, so clips can cross threads, and two players applying the same material at once race on state and uniforms.
Options: (a) protect state with Mutex<PBRMaterial.AnimatedState> and write uniforms from the locked result; (b) if animation is only applied on one thread (main or render), drop Sendable and @Sendable from AnimationClip.Property. Its closures take a non-Sendable Node, so @Sendable adds no safety, and it is what forces @unchecked here. (b) is more honest; check every caller of Property.get and set and AnimationPlayer before choosing.

- `2026-10-25T00:03:41Z`: Fixed with option (b). AnimationClip.Property and Path are no longer Sendable and their get/set closures are no longer @Sendable. AnimationClip itself was already non-Sendable and no caller relied on sending these. The built-in properties became static computed vars, because a static let of a non-Sendable type is not allowed. AnimatedMaterial dropped @unchecked Sendable. No unit test: the change is to type checking, and the compiler now rejects the race. Core, Composer and Demo build, and all tests pass.

---

## 229: Composer app and extensions build in Swift 5 language mode

+++
status: closed
priority: medium
kind: task
labels: area:composer, effort:s
created: 2026-10-24T22:32:50Z
updated: 2026-10-25T00:09:20Z
closed: 2026-10-25T00:09:20Z
+++

From a concurrency review. The SceneSprocketsComposer, SceneSprocketsQuickLook and SceneSprocketsThumbnail targets use SWIFT_VERSION = 5.0 (pbxproj and SceneSprocketsComposer-Shared.xcconfig), while the packages they use build in Swift 6 mode. Swift 6 data-race checking is off for the app entry point, PreviewViewController and ThumbnailProvider. Set SWIFT_VERSION = 6.0 for all three targets, fix any diagnostics, and keep SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor for the app.

---

## 230: Composer: replace the Task.yield ordering hack in the folder importer

+++
status: closed
priority: low
kind: bug
labels: area:composer, effort:xs
created: 2026-10-24T22:32:51Z
updated: 2026-10-25T00:11:39Z
closed: 2026-10-25T00:11:39Z
+++

From a concurrency review. ComposerView's folder importer (#213) reports 'not inserted' on cancel from .onChange(of: isChoosingFolder) by starting Task { @MainActor in await Task.yield(); ... }, hoping the importer's completion has run by then. yield() does not guarantee that, so a successful pick can still show the cancel message first. Replace it with state: store the importer result, or drop the separate cancel message for the panel and keep only the alert's explicit Cancel. Avoid unstructured tasks for ordering.

- `2026-10-24T23:51:40Z`: Related: #213 (introduced the hack).
- `2026-10-25T00:11:39Z`: Fixed with fileImporter's onCancellation callback (the allowsMultipleSelection variant) instead of onChange + Task.yield. No unit test: the file panel can't be driven from tests. Verify by hand: insert a .gltf with external buffers, choose Cancel in the folder panel; then repeat and pick the right folder (no cancel message should appear).

---

## 231: SceneView: closure-based camera binding rebuilt every body pass

+++
status: closed
priority: high
kind: bug
labels: area:ui, effort:s
created: 2026-10-24T23:49:32Z
updated: 2026-10-24T23:58:47Z
closed: 2026-10-24T23:58:47Z
+++

From a SwiftUI house-rules review. SceneView.cameraBinding (SceneView.swift around line 368) is a Binding(get:set:) rebuilt on every SceneView body pass and passed to CameraControl. SceneView re-runs whenever its parent changes (constantly in the Composer), and closure bindings break SwiftUI's diffing, so camera control and its gesture state get rebuilt. This is in the library, so it affects every app.
Fix: keep one @State camera matrix as the source of truth in SceneView. Pass $camera to CameraControl. Sync the external binding with onChange in both directions, guarded against loops. Measure with the SwiftUI instrument during an orbit in the Composer before and after.

- `2026-10-24T23:51:39Z`: Related: #224 (SceneView's decorations and overlay closures).
- `2026-10-24T23:58:47Z`: Fixed: CameraControl now takes $controlledCameraMatrix (a stable @State). Two onChange handlers sync it with the external or internal camera, guarded against echo loops. No unit test: binding identity across SwiftUI body passes can't be reached from a unit test. Verified by building the core, the Composer and the Demo, and by the existing test suites.

---

## 232: ComposerView recomputes editorState (a full graph walk) on every body pass

+++
status: closed
priority: high
kind: bug
labels: area:composer, area:ui, effort:s
created: 2026-10-24T23:49:33Z
updated: 2026-10-25T00:00:30Z
closed: 2026-10-25T00:00:30Z
+++

From a SwiftUI house-rules review. ComposerView has .onChange(of: model.editorState, initial: true) { document.updateEditorState() }. editorState is computed: selectedNodes and lockedPaths each walk the whole graph. Measured at 1.36 ms per call with 500 nodes (DragPerformanceTests). It runs on every ComposerView body evaluation. Body must stay fast and side-effect free.
Fix: add an editorStateRevision to EditorModel, bumped by every setter that changes saved editor state (camera, render settings, gizmo mode and space, selection, locks, inspector visibility, sidebar), and observe that instead. Or call document.updateEditorState() from those model methods through a callback.

- `2026-10-24T23:51:39Z`: Related: #227. Both are about how editor and scene state reach the document; one capture point on the main actor could serve both.

---

## 233: SwiftUI structure: turn stateful private some View sections into View structs

+++
status: closed
priority: medium
kind: task
labels: area:composer, area:demo, effort:s
created: 2026-10-24T23:49:33Z
updated: 2026-10-25T00:10:48Z
closed: 2026-10-25T00:10:48Z
+++

From a SwiftUI house-rules review ('private var foo: some View is generally an anti-pattern'). Extract into View structs, since these read several properties or have behavior:
- Composer SceneInspectorView: backgroundSection, environmentSection become BackgroundSectionView, EnvironmentSectionView
- Composer ScenePreviewView: contextMenuItems becomes ScenePreviewContextMenuView(model:pointer:)
- Demo NodeInspectorView: generalSection, transformSection, contentSection, cameraSection become ...SectionView
Leave as is: AssistantPanel.missingCredentials (static, no inputs) and SceneNodeRow.row (tiny fragment).

- `2026-10-24T23:51:40Z`: Related: #224 and #234 (conventions cleanup in the same files).

---

## 234: SwiftUI conventions cleanup: View suffixes, NSEvent, padding, previews

+++
status: closed
priority: low
kind: task
labels: area:composer, area:demo, area:ui, effort:s
created: 2026-10-24T23:49:33Z
updated: 2026-10-25T00:15:49Z
closed: 2026-10-25T00:15:49Z
+++

From a SwiftUI house-rules review.
- View suffix: MultipleSelectionSection, LightSection, MaterialSection, AssistantPanel, AddShapeMenu, GizmoToolbarContent (or make it a ToolbarContent type) in the Composer; SceneNodeRow, VectorRow, ColorRow in the Demo.
- ScenePreviewView.isExtendingSelection reads NSEvent.modifierFlags. Use SwiftUI's onModifierKeysChanged to track EventModifiers instead: no AppKit and no #if.
- Hard-coded spacing and padding: SceneView statistics overlay .padding(4) and .padding(8); ComposerView sidebar picker .padding(8); Demo NodeInspectorView HStack(spacing: 8) and (spacing: 6). Keep the color swatch frame. Comment why CodePanel forces a font size (slide code).
- NodeInspectorView ForEach(0..<materialCount, id: \.self) over a range that changes size: iterate materials.indices or give slots stable ids.
- Previews for leaf views: LightSection, MaterialSection, MultipleSelectionSection, DefaultCameraInspectorView, DefaultLightingInspectorView, Demo SceneNodeRow, VectorRow, ColorRow, CodePanel.
The Task.yield hack is #230.

- `2026-10-25T00:15:49Z`: Done. Renamed 9 types plus their files to add the View suffix (word-boundary sed). NSEvent replaced with onModifierKeysChanged, stored in the unobserved PointerTracker. Outer paddings now use the default; the statistics badge keeps its 4 pt inset, with a comment. Demo spacings dropped. CodePanel's font size is commented. The materials ForEach uses indices. Previews added: LightSectionView, MaterialSectionView, MultipleSelectionSectionView, DefaultCamera and DefaultLighting inspectors, Demo VectorRow and ColorRow, CodePanelView. Skipped: SceneNodeRowView (needs a DemoScene) and a FolderAccessRequest preview (alert content). Check by hand that Shift-click still extends the selection: onModifierKeysChanged may need the view to be focused.

---

## 235: SceneView: decorations, overlay and onTapAt closures make SceneView never compare equal

+++
status: closed
priority: medium
kind: enhancement
labels: area:ui, area:composer, effort:m
created: 2026-10-25T00:07:58Z
updated: 2026-10-25T14:08:02Z
closed: 2026-10-25T14:08:02Z
+++

Split out of #224. ScenePreviewView builds SceneView's decorations, overlay and onTapAt closures in its body, so SceneView never compares equal and its body re-runs on every model change. This is a library API design change. Options: (a) Equatable wrapper values keyed on what the closures capture (settings, selected ids, revisions); (b) decoration and overlay objects with identity held by the model, passed by reference. Measure with the SwiftUI instrument during a gizmo drag before choosing.

\- `2026-10-25T00:33:41Z`: Related: #240 (picking and viewport module would replace these closures' viewport rebuilding).
\- `2026-10-25T00:42:28Z`: Punted (auto-issue-fixer) with a recommendation not to do this as written. What I checked: ScenePreviewView's body reads renderSettings, camera (for camera.target), sceneGraph, selectedIDs and selectedNodes. It does not read transformRevision.
- Gizmo drag: only transformRevision changes, so ScenePreviewView and SceneView do not re-run, closures or not.
- Camera orbit: model.camera changes every frame, so ScenePreviewView re-runs. But SceneView must re-run anyway, because its camera binding's value changed.
- Settings or selection changes: the closures really do change (they capture settings and selected ids), so SceneView should re-run.
Making the closures Equatable (keyed wrappers) or turning them into objects would be a public API change with no hot path to gain. It also wouldn't make SceneView equal, since renderers, manipulator, delegate and Camera are existentials.
Not measured with Instruments; this is from reading what each body observes.
Unblocker: OK to close as won't-fix? A cheap related tweak: pass cameraTarget so the preview doesn't observe all of model.camera, if orbit-time body cost ever shows up in a profile. #240 (picking and viewport) covers the closures' duplicated viewport maths.

\- `2026-10-25T14:08:02Z`: Done at the user's request (the earlier punt recommended won't-fix).
- SceneView gains closuresID: AnyHashable? (last init parameter, source compatible) and an isolated '@MainActor Equatable' conformance. Equal only when closuresID is non-nil and equal, and every other input matches:
  - objects by identity (scene graph, point of view, delegate, shadows, audio, manipulator);
  - renderers through Equatable (BlinnPhong and ShaderMaterial renderers are now Equatable; PBRMaterialRenderer by identity; any other renderer counts as changed);
  - cameras by mask, projection matrix and reverse Z; the camera binding by value; fog/post-processing presence captured at creation, because body reads it.
- Composer: ScenePreviewView passes ScenePreviewClosuresID (render settings, selected ids, display scale, outline color, which is everything its closures capture by value) and applies .equatable(). RenderSettings is now Hashable.
- Found along the way: RenderSettings.shadows created a new SceneGraphShadows on every read, so the preview got fresh shadow state on every update. EditorModel now keeps one instance.
Tests: SceneViewEquatableTests (equal with the same inputs and id; unequal for nil or different ids, options, new shadows, camera value, renderer). Not measured with Instruments; body skips happen when ScenePreviewView re-runs with nothing SceneView uses changed.

---

## 236: Architecture: one edit/undo path for scene changes

+++
status: closed
priority: medium
kind: enhancement
labels: area:composer, architecture, effort:l
created: 2026-10-25T00:27:37Z
updated: 2026-10-25T00:47:21Z
closed: 2026-10-25T00:47:21Z
+++

From an architecture review (deepening candidate 1).
Cluster: EditorModel's ~15 setters (each registers its own undo and bumps revision counters), editSelection, gizmo drag begin/continue/end, AssistantTurnUndo (swaps the undo manager), SceneTools' string-based edits, InspectorProperties.
Problem: every edit path must remember the same steps: register undo, group it, set an action name, bump the right revision, skip locked nodes. #215, #223 and the test-runner undo-grouping crashes came from this. The same operations exist three times (direct setters, inspector properties, assistant tools).
Dependency category: in-process.
Direction: one deep editing module (for example apply(edit, actionName:)) that owns undo, grouping, lock rules and change notification. Callers describe the change.
Tests: replace the per-setter 'X undoes' tests with boundary tests: apply an edit, undo it, assert on the scene and the change notification.
Next step: run the improve-codebase-architecture interface-design step, then write an RFC.

\- `2026-10-25T00:33:42Z`: Related: #237 (design together: the edit path is the natural owner of change notification), #239.
\- `2026-10-25T00:47:21Z`: Design and implementation:
- EditorModel.perform(actionName, affecting: SceneAspects, change, revert:) is the one way to change the scene undoably. It runs change, calls notify(aspects), and registers revert as the undo step; redo re-runs change. change and revert never register undo themselves.
- EditorModel.transaction(actionName) { ... } groups several performs into one step. It replaces the hand-written begin/end grouping in the gizmo drag end, group, ungroup, move up/down, editSelection and drop to floor.
- notify(_ aspects:) is now the only place that bumps transformRevision, visibilityRevision and environmentRevision. SceneAspects is transform, visibility, label, content, structure, environment; the aspect-to-revision map lives in one function, which sets up #237. bumpRevision() is removed.
- Rewritten: setEnvironment, setTransform, setLocked, setVisible, setActive, delete, insert, reparent, setLabel, setLight, setMaterial. Every registerUndo call outside AssistantTurnUndo is gone.
Behavior changes: rename and structural edits now also bump visibilityRevision, so tree rows refresh. Delete, insert and reparent now notify. Group places the new node before inserting it, so no stray transform undo.
Tests: transformChangeUndoes is replaced by SceneEditBoundaryTests.editUndoesAndRedoes, a parameterized test over 13 kinds of edit. Each case checks that the saved scene.json changes, that undo restores it byte for byte, that redo re-applies it, that the undo name is right and that a revision moved. The case-specific tests (hidden subtree, locked nodes, assistant turn) stay, because they check more than undo.
Not done: SceneTools and InspectorProperties already go through the setters, so they get this for free; no separate rewrite was needed.

---

## 237: Architecture: scene change observation instead of manual revision counters

+++
status: closed
priority: medium
kind: enhancement
labels: area:composer, area:scenegraph, architecture, effort:l
created: 2026-10-25T00:27:38Z
updated: 2026-10-25T00:49:49Z
closed: 2026-10-25T00:49:49Z
+++

From an architecture review (deepening candidate 2).
Cluster: SceneGraph.Node (not observable, SceneSprockets #155), EditorModel.transformRevision and visibilityRevision, '_ = transformRevision' and '_ = localTRS(of:)' reads written only to make views update, editorState's graph walks, ComposerDocument.attach's withObservationTracking.
Problem: nodes don't announce changes, so every reader must know which counter to read and every writer which counter to bump. A missing bump leaves a view stale; a too-broad read makes it lag (#215, #223, #232).
Dependency category: in-process.
Direction: a deep change-tracking module, either in the library (observable or revisioned nodes per aspect: transform, visibility, content) or in the editor as the single owner of mutations (pairs with the edit/undo issue).
Tests: replace the counter-bump tests and parts of DragPerformanceTests with 'change X, readers of X see it, readers of Y don't re-run' tests.
Related: #155.

\- `2026-10-25T00:33:42Z`: Related: #236.
\- `2026-10-25T00:49:49Z`: Design call: the change tracking lives in the editor, not the library.
Why not observable nodes in SceneSprockets (#155): the renderer reads node properties for every node every frame. Observation registrar calls on those hot paths cost something for every app, and nothing outside the editor needs it. After #236 every undoable edit goes through EditorModel.perform, so the editor can be the single owner of change notification.
Implemented: one private revision per SceneAspects aspect (transform, visibility, label, content, structure, environment). observe(_ aspects:) is the only reader and notify(_ aspects:) the only writer. The '_ = transformRevision' and '_ = localTRS' reads are gone; readers say what they depend on: localTRS .transform; materials and selectedLight .content; isVisible, isActive and isDefaultLighting .visibility (plus structure and content where needed); bounds transform+visibility+content+structure; the tree observes .structure via outlineRoots and labels via displayName(of:).
Fixes along the way: the tree now refreshes on add, delete and move and on rename (before, it relied on the selection changing). Material and light edits no longer re-run views that only show transforms.
Remaining direct mutations: gizmo drags (notify(.transform) in continueGizmoDrag) and the temporary set-and-restore in reparentKeepingWorldTransform and dropToFloor (restored before returning).
Tests: SceneEditBoundaryTests now checks notification through withObservationTracking. New observersOnlySeeTheirAspect. treeRowStateIgnoresDrags still passes.

---

## 238: Architecture: document save as a main-actor capture plus a thread-free writer

+++
status: closed
priority: medium
kind: enhancement
labels: area:composer, area:document, architecture, effort:l
created: 2026-10-25T00:27:38Z
updated: 2026-10-25T00:41:38Z
closed: 2026-10-25T00:41:38Z
+++

From an architecture review (deepening candidate 3).
Cluster: ComposerDocument (@unchecked Sendable, lock, savedEditorState), SceneArchive.write, EditorState (path encoding), DocumentPreview rendering, the off-main save on quit.
Problem: snapshot needs the live graph (main actor), file I/O, a GPU render and the editor state, in one function that can run on any thread. #227 is punted on this; #204 and #232 also touched it.
Dependency category: local-substitutable (temporary directory, system default Metal device).
Direction: split into a cheap immutable capture made on the main actor and a writer that runs on any thread (files plus preview). See #227 option (c).
Tests: replace the round-trip tests (documentRoundTrips, editorStateRoundTrips, preview tests) with capture-then-write tests, plus 'capture is unaffected by later edits'.
Related: #227, #204, #232.

\- `2026-10-25T00:33:42Z`: Related: #227. User chose option (c); #227 will be fixed as part of this.
\- `2026-10-25T00:41:38Z`: Done together with #227, in one commit. They are one change.
Design: SceneArchive.capture(_:textureCache:) encodes the graph on the owning thread into a Sendable Capture (scene.json data plus texture file data). Capture.write(to:) writes it on any thread, and SceneArchive.write is now capture plus write. MTLTexture is not Sendable, so the capture holds texture bytes, not textures. A TextureCache keyed by texture identity reads each texture back from the GPU once, so later captures only re-encode JSON.
ComposerDocument.attach captures after every undo group close, undo or redo of the editor's undo manager, coalesced to once per main-actor turn.
snapshot: on the main thread it captures fresh and renders the preview from the live graph. Off the main thread it writes the last capture and renders the preview from the bundle it just wrote, so it never touches the live graph.
Limits: an edit with no undo step (mid-drag) is not in an off-main save until its undo step lands. The off-main preview misses anything the archive cannot save (#157/#158).
Tests: offMainSnapshotSavesTheCapturedScene (failed before the fix: saved the live label), captureIsUnaffectedByLaterEdits (core), and snapshotWorksOffTheMainThread now uses attach.

---

## 239: Architecture: one material editing module (PBR rebuild, kinds, presets, parameters)

+++
status: closed
priority: low
kind: enhancement
labels: area:composer, area:materials, architecture, effort:m
created: 2026-10-25T00:27:38Z
updated: 2026-10-25T00:54:19Z
closed: 2026-10-25T00:54:19Z
+++

From an architecture review (deepening candidate 4).
Cluster: MaterialEditing.editedPBR (rebuilds PBRMaterial with the device, 5 callers), MaterialKind conversions, MaterialPreset, PBRParameters tables, MaterialSectionView, SceneTools' material update, setBaseColor.
Problem: the PBR material is a class whose uniforms are mutated in place and shared with the renderer. Each caller re-implements 'copy, change, rebuild, set with undo'; the inspector, the assistant and multiple selection each have their own route.
Dependency category: local-substitutable (system default Metal device).
Direction: a material editing module that takes value-level edits (property, kind, preset, color) and returns or applies the rebuilt material through the edit/undo path.
Tests: replace the separate material-type, preset, PBR-edit and glass tests with one 'edit material property, check the result and undo' suite.

\- `2026-10-25T00:54:18Z`: Design and implementation: edits are values, applied in one place.
- MaterialEdit enum: kind, preset, baseColor, uniforms (closure), doubleSided, blinnPhong (closure). MaterialEdit.applying(_ edits:to:device:) applies a list to one material and returns the new material, or nil if nothing applied.
- It works on a draft, so PBR uniform and double-sided changes pile up and the PBRMaterial is rebuilt once, keeping textures and render state. Edits that don't fit (uniforms on Blinn-Phong, color on a textured diffuse, kind already set) are skipped.
- EditorModel.editMaterials(of:at:actionName:_:) throws, builds every edited material first, then sets them in one transaction (one undo step, nothing changed on error).
- Callers moved: inspector material subscripts (kind, uniforms, double-sided, Blinn-Phong), the preset menu, setBaseColor (multiple selection) and SceneTools' material update (previously ~40 lines of its own conversion and rebuild logic). Only MaterialEdit calls editedPBR and converted now.
Behavior: SceneTools applying a preset and metallic/roughness now rebuilds the PBR material once instead of twice. Kind on the same kind is a no-op, where it used to rebuild PBR and drop textures.
Tests: materialEditsApplyAsValues replaces materialEditsReplaceAndUndo (kind, skip rules, combined PBR edits that keep textures, presets with color, glass). A preset+uniforms case was added to the edit/undo boundary test. Existing PBR-parameter and glass tests pass unchanged.

---

## 240: Architecture: one picking and viewport module for clicks, menus, decorations and gizmo

+++
status: closed
priority: low
kind: enhancement
labels: area:composer, area:ui, architecture, effort:m
created: 2026-10-25T00:27:38Z
updated: 2026-10-25T00:57:38Z
closed: 2026-10-25T00:57:38Z
+++

From an architecture review (deepening candidate 5).
Cluster: SceneView onTapAt hit test, DebugShapes.hitTest, EditorModel.node(at:viewSize:), SceneViewport built in 3 places, gizmo hit filters, decoration and overlay closures (#235).
Problem: clicking, the context menu and decorations each rebuild the camera, projection and viewport and pick in their own order (light and camera shapes first, then meshes). The closures also stop SceneView comparing equal.
Dependency category: in-process.
Direction: one viewport and picking value (camera, projection, size, display scale) with pick(at:) that applies the shape-first rule; decorations and overlays take it instead of rebuilding it.
Tests: replace the DebugShapes hit tests and the Composer pick tests with pick-at-point tests at one boundary.
Related: #235, #220.

\- `2026-10-25T00:33:41Z`: Related: #235.
\- `2026-10-25T00:57:38Z`: Design and implementation: one viewport constructor, one editor picking function.
- Core: SceneViewport.init(cameraMatrix:camera:viewSize:drawableSize:) builds the viewport the way SceneView draws it, converting reverse-Z projections to standard depth. SceneView.viewport() and SceneView's own tap hit test both use it now (the hit test used to build a separate ViewProjection). New test viewportFromCameraCastsTheProjectionsRays checks it gives the projection's own rays for standard, reversed and reversed-infinite depth.
- Composer: EditorModel.viewport(viewSize:) and node(at:in:) hold the single pick rule (light and camera shapes first when shown, then the nearest mesh in the camera's category mask). Clicks (onTapAt) and the context menu (node(at:viewSize:)) both call it; ScenePreviewView no longer re-implements shape-first or uses SceneView's mesh hit. The context menu's viewport also now handles reverse-Z correctly (it used the raw projection matrix before; shape hits only used x and y, so no visible bug).
Not changed: the decorations closure still builds its viewport from the render context's matrices. That is the per-frame render camera, not a pick, so it stays. #235 (closures) stays punted.
Tests: the core test above; the existing nodeUnderPointer and debugShapesDrawAndPickLightsAndCameras pass.

---

## 241: Composer crashes in a SwiftUI force-unwrapped binding while the assistant builds a scene

+++
status: closed
priority: critical
kind: bug
labels: area:composer, area:ui, effort:s
created: 2026-10-25T03:57:17Z
updated: 2026-10-25T04:00:21Z
closed: 2026-10-25T04:00:21Z
+++

Repro (user): ask the assistant to create a scene. The app stops with EXC_BREAKPOINT on the main thread in SwiftUICore BindingOperations.ForceUnwrapping.get(base:), under ProjectedLocation.update chains (5 levels deep) during DynamicBody.updateValue / GraphHost.flushTransactions. No app frames in the backtrace; console noise (DetachedSignatures, ViewBridge) looks unrelated.
ForceUnwrapping is what Binding($optional) produces. When the optional becomes nil while a view still holds the unwrapped binding, reading it traps. Likely cause (not verified): the unwrapped bindings added in #224 (commit c7159c8f):
- NodeInspectorView: if let light = Binding($model.selectedLight)
- MaterialSectionView: Binding($model[materialKind: index]), Binding($model[blinnPhong: index, actionName:]), uniforms(_:) -> Binding($model[pbrUniforms: index, actionName:]); then projected further (dynamicMember, .linearColor, [double:]), which matches the nested ProjectedLocation frames.
These read the *selected* node. The assistant changes the selection and the materials (kind conversions, deletes) between view updates, so an inspector built for the old selection can re-read its binding after the value turned nil, for example a material that is no longer Blinn-Phong or PBR, or a selection that is no longer a light.
Fix direction: don't unwrap model-derived optionals with Binding($x). Give the subscripts non-optional values with a harmless default on get and a no-op set when missing (or key the sections by node id and material kind with .id(...) so they are rebuilt). Then reproduce with a test that changes the selection or material kind while a hosted inspector is alive, if one can be made to trap.

- `2026-10-25T04:00:21Z`: Fixed. The inspector no longer uses Binding($optional) on model-derived values. selectedLightForEditing and the materialKind, blinnPhong and pbrUniforms subscripts are non-optional: they read a default when the light or material is missing or of another kind, and writes then do nothing (MaterialEdit already skips edits that don't fit). The sections still decide whether to show from the optional values (selectedLight, model[material:]). New InspectorCrashTests host NodeInspectorView in an NSHostingView and change the light or material kind under it, then remove them. Before the fix the test process died with SIGTRAP (signal 5), the same trap as the report; after it, both pass. Not tried in the running app with the assistant.

---

## 242: Composer: pink garbage frames in complex scenes while the inspector is visible and the camera moves

+++
status: closed
priority: high
kind: bug
labels: area:renderer, area:composer, effort:m, external
created: 2026-10-25T14:33:10Z
updated: 2026-11-11T16:30:01Z
closed: 2026-11-11T16:30:01Z
+++

Video: '/Users/schwa/Shared/Desktop Stuff/Pink Bug.mov' (stays there until fixed). Scene: 114 meshes, 792,746 triangles, imported BMW glTF, PBR, no lights.
Observations (user):
- With the inspector hidden, complex scenes render fine while orbiting.
- With the inspector shown (second half of the video), complex scenes get pink garbage.
- When the camera stops (SwiftUI state stops updating), the pink stops.
- SwiftUI and AppKit compositing may use Metal 3; the renderer uses Metal 4.
What the video shows (frame scan at 30 fps from 6 s): only one corrupted frame, at about 7.17 s. The bottom ~2/3 of the viewport is tiled pink and black/white blocks with contour-like bands, while the top of the same frame (background, frame timing overlay) is correct. The tiling and the clean top band look like undefined texture memory being shown or sampled for part of the drawable, rather than a wrong shader color. That is a guess, not verified. FPS ~100 at the time (frame # ~36219).
Hypotheses to check, none confirmed:
1. Frame overlap or synchronization: when SwiftUI is busy (inspector re-rendering while the camera's @State changes), main-thread and Core Animation timing shift. A drawable, depth or intermediate texture could be presented or read before the Metal 4 queue finished writing it (missing waits or barriers between our passes and presentation). Related to #214's barrier work.
2. A shared intermediate texture (SelectionOutline targets, post-pass or depth copies, PBR prepass) reused by the next frame while the previous frame's GPU work or composition still reads it, with more than one frame in flight.
3. Memoryless or private depth: SceneView switches metalDepthStencilStorageMode and texture usage based on needsPostPasses or overlay. If a SwiftUI update flips those mid-flight (MTKView reallocates attachments), the next frame could see uninitialized memory. The inspector being visible means more SwiftUI updates; #235's equatable() may change how often SceneView re-runs.
Next steps: capture a GPU trace (gpucapture) during an orbit with the inspector visible and find the frame; turn on Metal API validation and shader validation; try maximumDrawableCount and frames-in-flight changes; log when MTKView attachment settings change; check whether disabling the selection outline, bounding boxes and statistics overlay avoids it.

\- `2026-10-25T14:51:25Z`: More info (user): it is much better in a Release build than in Debug, but still happens, much less often. My reading (not verified): this points at timing, not logic. Slower CPU-side work in Debug (Swift unoptimized SwiftUI and inspector updates, the per-frame scene walk, encoding) widens the window for a race, which fits a synchronization or reuse bug (hypotheses 1 and 2) more than a deterministic wrong state. Useful next check: make Release slower on purpose (sleep a few ms in the frame closure, or in SwiftUI updates) and see whether the rate goes back up.
\- `2026-10-25T15:45:31Z`: GPU capture analysis (/tmp/pinkcap/orbit.gputrace, Debug build, inspector visible, 120 frames):
- Each frame is one MTL4CommandBuffer (3 allocators, so up to 3 frames in flight) with passes: PBR Transmission Scene, Transmission Backdrop, Back Faces, Mipmaps, the main scene pass (drawable + MTKView depth), Selection Mask, JumpFlood, Selection Outline.
- PBR Transmission Scene (@tex10 RGBA16Float color, @tex11 depth), Selection Mask (@tex8) and MTKView depth (@tex7) are the same textures in every frame. Only the drawable alternates.
- Every pass starts with a Metal 4 queue barrier EXCEPT 'PBR Transmission Scene', the first pass of the frame. It clears and re-renders @tex10/@tex11 with nothing ordering it after the previous frame's main pass, whose fragment shaders sample @tex10, or the previous frame's mipmap and backdrop blits. Metal 4 does not order submissions on a queue, so under CPU load (Debug, busy SwiftUI) frames bunch up and overlap: a likely cause of the garbage. Fits all observations: timing-dependent, only while the camera moves (identical frames hide stale reads), only in scenes with transmission.
- Checked and fine: the GraphicsContext3D join buffer is created each frame and removed from the residency set 3 frames later (matches frames in flight); outline mask, JumpFlood and depth passes have queue barriers.
- The replayer failed to load the trace (XPC connection interrupted), so I could not fetch images of the bad frame from it.
Fix: MetalSprocketsPBR #22, commit 168a00f6 (local, not pushed): QueueBarrier(after: [.fragment, .blit], before: .fragment) at the start of the PBR Transmission Scene pass.
To finish: push MetalSprocketsPBR, update the MetalSprocketsPBR pin in the 4 Package.resolved files, re-test in Debug with the inspector visible, and re-capture to confirm the barrier is on the first pass.

- `2026-11-04T20:48:50Z`: Checked: the MetalSprocketsPBR fix (168a00f6, queue barrier before the PBR Transmission Scene pass) is pushed and included in MetalSprocketsPBR 0.0.3, which SceneSprockets already resolves (Package.resolved pins 693714e4, tag 0.0.3). No code change left here. Not closing: the bug is timing-dependent and needs a manual repro (Debug build, inspector visible, orbit the BMW scene). Unblocker: confirm the pink frames are gone, then close.
- `2026-11-07T15:49:55Z`: Autonomous run: re-checked. The resolved MetalSprocketsPBR checkout has QueueBarrier(after: [.fragment, .blit], before: .fragment) at the start of the PBR Transmission Scene pass (PBRTransmissionPass.swift:147), so the fix is in the build. Punting: the bug is timing-dependent and only reproduces by hand (Debug build, Composer inspector visible, orbiting the BMW glTF scene); no automated test can show it. Unblocker: run that repro once; if no pink frames appear, close.
- `2026-11-07T16:59:58Z`: Question 1 (verify): Debug build, Composer inspector visible, orbit the BMW glTF scene: are the pink frames gone with MetalSprocketsPBR 0.0.3?
- `2026-11-08T03:38:39Z`: Verified (per schwa): the pink frames still happen with MetalSprocketsPBR 0.0.3. Nothing more to do in SceneSprockets; schwa is filing a report with Apple. Blocked on Apple.
- `2026-11-11T16:30:02Z`: Closed per schwa: the remaining pink frames are an Apple issue, reported to Apple. Nothing left to do in SceneSprockets.

---

## 243: README says Blinn-Phong supports only point lights, but it lights directional and spot lights

+++
status: closed
priority: low
kind: documentation
labels: effort:xs, area:docs
created: 2026-10-30T14:40:28Z
updated: 2026-11-04T21:00:41Z
closed: 2026-11-04T21:00:41Z
+++

README Limitations says: "The Blinn-Phong shader supports only point lights."

The Blinn-Phong fragment shader handles BLINN_PHONG_LIGHT_DIRECTIONAL and BLINN_PHONG_LIGHT_SPOT, and ShadowsDemo uses directional and spot lights with BlinnPhongSceneMaterial. A directional sun light renders correctly in an external app (TreeAppreciator).

Expected: the README matches the shader.

---

## 244: Package.swift uses local path dependencies, so external consumers resolve sibling checkouts

+++
status: closed
priority: medium
kind: none
labels: release
created: 2026-10-30T14:40:28Z
updated: 2026-11-01T22:36:24Z
closed: 2026-11-01T22:36:24Z
+++

Package.swift on main depends on MetalSprockets and MetalSprocketsPBR with `.package(path: "../MetalSprockets")` and `.package(path: "../MetalSprocketsPBR")`, marked "TEMP #242: local fix, do not commit". Commit 3fdd7a98 ("Switch to local package dependencies…") is on main.

A package outside the MetalSprockets folder can only use SceneSprockets through an absolute local path, and only on a machine with those sibling checkouts. TreeAppreciator (~/Projects/Scratch/TreeAppreciator) has to use `.package(path: "/Users/schwa/Projects/Current/MetalSprockets/SceneSprockets")`.

---

## 245: Deprecation warnings when building SceneSprockets

+++
status: closed
priority: low
kind: task
labels: effort:xs, area:renderer, area:ui
created: 2026-10-30T14:40:28Z
updated: 2026-11-04T21:00:18Z
closed: 2026-11-04T21:00:18Z
+++

Building a consumer app (Xcode 27.2) shows two warnings from SceneSprockets:

```
Sources/SceneSprockets/UI/SceneViewManipulator.swift:34: 'init(viewMatrix:projectionMatrix:isReversedDepth:viewSize:)' is deprecated: replaced by 'init(viewMatrix:projectionMatrix:isReverseZ:viewSize:)'
Sources/SceneSprockets/Renderer/SceneGraphRenderer.swift:333: 'reversedDepth' is deprecated: renamed to 'reverseZ'
```

---

## 246: Blinn-Phong ignores per-vertex colors

+++
status: closed
priority: low
kind: enhancement
labels: effort:s, area:renderer
created: 2026-10-30T14:40:29Z
updated: 2026-11-04T20:54:17Z
closed: 2026-11-04T20:54:17Z
+++

The Blinn-Phong vertex input has only position, normal and textureCoordinate. A mesh with a `.color(0)` attribute renders with the material colour only.

Procedural meshes with many colours (for example a low-poly tree with varied leaf shades) must be split into one submesh and one material per colour. TreeAppreciator uses about 15 submeshes per tree for this.

---

## 247: No gradient or procedural sky background without PBR

+++
status: closed
priority: low
kind: feature
labels: effort:m, area:renderer
created: 2026-10-30T14:40:29Z
updated: 2026-11-04T20:57:50Z
closed: 2026-11-04T20:57:50Z
+++

With only BlinnPhongMaterialRenderer, `SceneGraph.Environment.Background` can be `.none` or a flat `.color`. `.environment` needs a PBR environment map and the PBR renderer.

To get a sky gradient, TreeAppreciator draws an inside-out sphere mesh with an emission texture. That mesh is ordinary geometry, so it is fogged, counts in scene bounds and needs castsShadow false.

---

## 248: SceneView cannot show more than one scene graph or viewport in one view

+++
status: open
priority: low
kind: feature
labels: effort:l, area:ui, deferred
milestone: Demo
created: 2026-10-30T14:40:29Z
updated: 2026-11-23T02:14:51Z
+++

Comparing two scenes side by side (TreeAppreciator shows two trees with a shared camera) needs two SceneViews. Each one makes its own RenderView, drawable, shadow maps, particle runtimes and pipeline setup, so a new pair pays the setup cost twice.

SceneView has no way to draw several scene graphs into split viewports of one RenderView. SceneGraphElement inside a custom RenderView is possible, but then SceneView features (camera control, taps, actions, constraints, particles) must be rebuilt by hand.

Deferred (2026-11-12). Design points when it comes back:
- API shape: a SceneView taking viewports, a separate MultiSceneView, or public building blocks (SceneGraphElement plus a reusable scene runtime).
- Camera control shared across viewports (TreeAppreciator) or per viewport, and which viewport gets gestures.
- Shadow maps and particle runtimes per viewport or shared; taps must report which viewport was hit.

---

## 249: Bundled third-party glTF assets have no license or attribution

+++
status: closed
priority: medium
kind: documentation
labels: area:docs, release
created: 2026-11-01T22:28:08Z
updated: 2026-11-01T22:36:24Z
closed: 2026-11-01T22:36:24Z
+++

Demo/Packages/SceneSprocketsDemos/Sources/SceneSprocketsDemos/Resources/ contains Fox.glb and DiffuseTransmissionPlant.glb. They appear to come from the Khronos glTF sample models, which can carry attribution-required licenses (e.g. CC-BY).

Nothing in the repo (README, LICENSE, or a NOTICE/credits file) states their source, authors, or licenses. This blocks a public open-source release.

---

## 250: SceneGraph storage is not shared with ECS-based apps (SwiftECS backend umbrella)

+++
status: closed
priority: low
kind: feature
labels: umbrella, area:scenegraph, effort:xl, has-subtasks
depends: 263, 264, 265, 266, 267, 268, 269
created: 2026-11-04T19:49:40Z
updated: 2026-11-05T23:02:28Z
closed: 2026-11-05T23:02:28Z
+++

Umbrella issue: move SceneGraph storage onto SwiftECS, mostly hidden behind the current API.

## Goals

- Keep the public API (`SceneGraph`, `Node`, properties, traversal) working for most users without changes.
- Give ECS-based apps direct access to the underlying `World`. They can attach their own components to scene entities and run systems over them.
- Let the renderer and simulation use ECS queries instead of tree traversal where that helps.

## Reasoning

- `Node` already acts like an entity with optional parts: content, light, camera, physics body, skin, morph data, particles, audio, LOD, actions. These map naturally to components.
- SwiftECS has a `ChildOf` relationship that can model the hierarchy.
- Today, apps built around an ECS must mirror their state into the scene graph by hand. A shared storage removes that duplication.

## Known problems to resolve

- Toolchain: SwiftECS requires Swift 6.4. SceneSprockets is on tools 6.2.
- Observation: `Node` is `@Observable`. Direct writes to the `World` do not notify SwiftUI.
- Revisions and transactions are updated in `Node` `didSet`. Direct ECS writes skip them, so caches, revisions and undo can go stale.
- Identity: `Node` is a reference type with a weak `parent` and `ObjectIdentifier` ids. The mapping between entities and nodes, and node lifetime after entity destruction, is undefined.
- Child order: `children` is ordered. `ChildOf` may not be.
- Per-access cost: property reads through the `World` may slow per-frame code that walks nodes.
- Archive, clone and per-node caches (`boundsCache`, `deformationCache`, `runningActions`) depend on the current storage.

## Planned sub-steps (to be filed separately)

1. Spike: `Node` backed by an entity for transform, content and hierarchy only. Existing tests pass.
2. Renderer flatten/culling uses ECS queries.
3. Revisions and observation driven from component change events.
4. Remaining node features, archive and clone.
5. Public `world` escape hatch and documentation for ECS-based apps.

\- `2026-11-04T19:50:06Z`: Additional goal: interop in both directions.

- Embed a scene graph into an app's existing SwiftECS World: SceneGraph uses a World it does not own and does not create its own.
- Or embed an app's ECS into a scene graph: the app attaches its own components and systems to the World that SceneGraph owns.

Open questions:
- Ownership and lifetime of the World when SceneGraph does not own it.
- Several scene graphs in one World: which entities belong to which graph (a root entity, or a scene membership component).
- Entities that the app creates with scene components but without a Node: does SceneGraph adopt them, ignore them, or create Nodes lazily.
- Systems order: where SceneSprockets' own systems (actions, constraints, physics, particles) run in the app's pipeline.

- `2026-11-04T20:45:00Z`: Related: #251 (large-world precision) and #252 (Float time) matter for the simulation-heavy apps this targets.
- `2026-11-05T17:23:44Z`: Sub-issues (in dependency order): #263 toolchain → #264 per-access cost / change events → #265 spike → #266 revisions/observation → #267 renderer queries → #268 remaining features/archive/clone → #269 World-sharing API.
- `2026-11-05T23:02:29Z`: Closed: all subtasks done (#263-#269, follow-ups #271-#281). Open follow-ups: #270 (steady-state node access cost, measure later) and #282 (SwiftECS is still a local path dependency).

---

## 251: Shaders lose precision far from the world origin

+++
status: closed
priority: medium
kind: bug
labels: effort:m, area:renderer
created: 2026-11-04T20:38:00Z
updated: 2026-11-04T20:52:18Z
closed: 2026-11-04T20:52:18Z
+++

ShaderMaterialTransforms passes modelMatrix, modelViewProjectionMatrix and cameraPosition as 32-bit floats in world space. In large scenes (SidraLine places units 50-100 km from the origin) a float only resolves about 4-8 mm there, so anything a shader derives from world positions close up is quantized.

Seen in SidraLine (its issue #40): flat-face normals from dfdx/dfdy of the world position show per-pixel speckle on objects near the camera. A 14 mm per-pixel step comes out as 11.7 or 15.6 mm from pixel to pixel. The app works around it in its own shaders by building a camera-relative position from (modelMatrix[3] - cameraPosition) plus the local offset; every ShaderMaterial user far from the origin has to do the same.

## Proposed fix (per schwa)

Provide camera-relative transforms to materials: subtract the camera position from model translations on the CPU in double precision, and pass a camera-relative model matrix with a rotation-only view matrix, so shaders never see large world coordinates.

\- `2026-11-04T20:43:11Z`: Target use cases: games like Harpoon or Kerbal Space Program.

- Very large coordinate ranges: ocean theaters of hundreds to thousands of km, or whole solar systems. Float32 world positions cannot cover these even at coarse precision.
- The camera moves across the full range and views objects close up anywhere in it, so precision is needed near the camera, wherever the camera is.
- Several views of the same world at very different scales (tactical map vs close-up 3D).
- Related: #252 (Float time) has the same kind of precision loss over long runs.

- `2026-11-04T21:06:14Z`: Follow-ups: #253 (Blinn-Phong), #254 (PBR), #255 (Float scene graph positions for very large worlds).

---

## 252: Time values use Float (precision loss, no units)

+++
status: open
priority: low
kind: enhancement
labels: area:scenegraph, effort:l, large-worlds
milestone: Big-World
created: 2026-11-04T20:42:33Z
updated: 2026-11-20T06:32:40Z
+++

Times, durations and delta times are plain `Float` across the public API: `Action` durations, `advanceActions(by:)`, `applyConstraints(deltaTime:)`, `Transaction.animate(duration:)`, particle `time` and `advanceParticles(by:)`, animation clip time and blending, `SceneView`, and physics stepping (~70 sites in Action, Animation, AnimationBlending, Particles, Constraint, Transaction, SceneView, SceneGraphPhysicsWorld, ModelIOSceneGraph).

Problems:
- Float32 has about 7 significant digits. Accumulated or absolute times (long-running particle `time`, animation playhead, elapsed time) lose sub-millisecond precision after hours, causing jitter.
- A bare number does not say its unit (seconds assumed) and does not separate durations from points in time.
- Inconsistent with platform time types (`TimeInterval`/`Double`, `Duration`, `ContinuousClock.Instant`) that callers usually have.

Changing it is a public API break across all of these. Part of #255.

Open question: which time type, and keep Float overloads as deprecated shims?
- (a) TimeInterval/Double everywhere: simple, matches CADisplayLink and AVFoundation.
- (b) Duration for durations, Double for accumulated time: typed, but awkward arithmetic.
- (c) Double only for accumulated or absolute time (particle time, animation playhead); Float stays for per-frame deltas and durations.

---

## 253: Blinn-Phong loses precision far from the world origin

+++
status: closed
priority: medium
kind: bug
labels: area:renderer, effort:m, large-worlds
created: 2026-11-04T21:06:11Z
updated: 2026-11-07T16:59:36Z
closed: 2026-11-04T21:15:18Z
+++

Follow-up to #251, which fixed ShaderMaterial and the debug view only.

BlinnPhong.metal computes worldPosition = modelMatrix * position and clip position = frame.viewProjection * world in 32-bit floats, in world space. Far from the origin (SidraLine: 50-100 km) a float resolves only about 4-8 mm, so anything derived from world positions near the camera is quantized:
- flat normals from dfdx/dfdy(worldPosition) for meshes without normals
- the normal-map tangent frame (perturbedNormal uses dfdx/dfdy of the position)
- view direction (cameraPosition - worldPosition) for specular
- point/spot light vectors and shadow-map lookups

Expected: Blinn-Phong surfaces near a camera far from the origin shade like the same scene near the origin.

- `2026-11-04T21:10:48Z`: Part of #255 (very large worlds).

---

## 254: PBR loses precision far from the world origin

+++
status: closed
priority: medium
kind: bug
labels: area:renderer, effort:m, large-worlds
created: 2026-11-04T21:06:11Z
updated: 2026-11-07T16:59:36Z
closed: 2026-11-04T21:20:43Z
+++

Follow-up to #251, which fixed ShaderMaterial and the debug view only.

The PBR path (MetalSprocketsPBR via PBRMaterialRenderer) passes world-space model matrices and camera position as 32-bit floats. Far from the origin (SidraLine: 50-100 km) world positions near the camera are quantized to about 4-8 mm, which affects screen-space derivatives, view vectors, lighting and transmission. The shaders live in MetalSprocketsPBR, so a fix likely spans both packages.

Expected: PBR surfaces near a camera far from the origin render like the same scene near the origin.

- `2026-11-04T21:10:48Z`: Part of #255 (very large worlds).

---

## 255: Umbrella: very large worlds (solar-system scale)

+++
status: open
priority: low
kind: feature
labels: area:scenegraph, effort:xl, umbrella, large-worlds
milestone: Big-World
depends: 256, 257, 258, 259, 260, 261, 253, 254, 252, 262
created: 2026-11-04T21:06:11Z
updated: 2026-11-20T06:32:40Z
+++

Node transforms and accumulated world transforms are simd_float4x4. Float32 resolves about 4-8 mm at 100 km and about 1 km at 1e10 m, so worlds at solar-system scale (Kerbal Space Program style; see #251 comments) cannot be represented, even though the renderers can now draw camera-relative (#251).

Affects: world transform accumulation, bounds, hit testing, culling, physics hand-off, archives.

Related: #250 (ECS storage), #252 (Float time). No orbit work planned.

Done: camera-relative rendering for Blinn-Phong, PBR, shadows, fog, particles, gizmos and culling (#253, #254, #257), and the SwiftJolt precision check (#258). Left: #256 (Double transforms, the core refactor), #259 and #260 (physics, build on #256), #261 (depth range), #262 (particles), #252 (time type).

Open question: how should origin shifts work across node transforms, physics and rendering: a floating origin, Double node transforms, or a moving reference frame? #256, #259, #260 and #261 depend on it.

---

## 256: Node and world transforms are Float

+++
status: open
priority: low
kind: feature
labels: area:scenegraph, effort:xl, subtask, large-worlds
milestone: Big-World
created: 2026-11-04T21:10:37Z
updated: 2026-11-20T06:32:40Z
+++

Node local transforms and accumulated world transforms (SceneGraph.visit/traverse, MeshEntry.worldTransform, bounds, hit testing) are simd_float4x4. Float32 resolves about 4-8 mm at 100 km and about 1 km at 1e10 m, so positions in very large worlds cannot be stored.

Part of #255.

---

## 257: Shadows, fog, particles, gizmos and culling use world-space Float matrices

+++
status: closed
priority: medium
kind: bug
labels: area:renderer, effort:m, subtask, large-worlds
created: 2026-11-04T21:10:37Z
updated: 2026-11-07T16:59:37Z
closed: 2026-11-04T21:19:14Z
+++

#251 made ShaderMaterial and the debug view camera-relative. These paths still build world-space Float view-projection matrices and lose precision far from the origin: shadow-map light view-projections (Shadows.swift, ShadowMask), FogPass inverseViewProjection, particle simulate/render view matrices, gizmos and SelectionOutline, frustum culling (meshEntriesInFrustum).

Part of #255.

- `2026-11-04T21:19:14Z`: Fixed: shadows (light views, casters, skinned joints, screen-space mask, receiver mask), fog, ambient occlusion, culling and the selection outline are camera-relative. Not done: particles and the transform gizmo, moved to #262. Culling at 2^20 m showed no wrong results in the edge sweep test before the change (camera position exactly representable); the change still removes the large-value math.

---

## 258: SwiftJolt double precision is unknown

+++
status: closed
priority: low
kind: task
labels: area:physics, effort:s, subtask, large-worlds
created: 2026-11-04T21:10:37Z
updated: 2026-11-07T16:59:37Z
closed: 2026-11-04T21:21:09Z
+++

Jolt supports a JPH_DOUBLE_PRECISION build (double positions, float elsewhere). It is not known whether SwiftJolt builds or exposes it, what its API looks like (RVec3), or what it costs. Needed to decide how physics works far from the origin.

Part of #255.

\- `2026-11-04T21:21:08Z`: Findings (SwiftJolt as resolved in SceneSprockets' .build/checkouts):
- Not enabled. CJolt is a prebuilt binary xcframework; Scripts/build-xcframework.sh passes no -DDOUBLE_PRECISION=ON, so Jolt is built in single precision (pins: joltc e6409c5a, JoltPhysics 05fcfbf7).
- The C header supports it: joltc.h has #if defined(JPH_DOUBLE_PRECISION) branches where JPH_RVec3 is three doubles and JPH_RMat4 has a double column3; otherwise JPH_RVec3 is a typedef of JPH_Vec3 (float). The module map does not define JPH_DOUBLE_PRECISION, so Swift sees the float layout.
- The Swift API is float-only: PhysicsWorld.position(of:), setPosition(of:to:), addBody(position:), CompoundChild(position:) etc. take SIMD3<Float>; RVec3 is used in about 40 places (Constraints, BodyLocking, JoltPhysics, Character, VirtualCharacter, Vehicles, ContactListener) and bridged from SIMD3<Float>.
- SceneSprocketsPhysics (SceneGraphPhysicsWorld) passes world-space SIMD3<Float> poses to these.

What enabling it would take, in SwiftJolt: build a second (or replacement) xcframework with DOUBLE_PRECISION=ON; define JPH_DOUBLE_PRECISION for Swift (module map or a separate CJoltDouble module, since one module cannot expose both layouts); change the RVec3/RMat4 bridging to SIMD3<Double>/double matrices; change public position APIs to Double (or add Double overloads). Cost: not measured; Jolt documents double precision as somewhat slower and larger, with only positions in double.

For #259 the alternative needs no SwiftJolt change: keep Jolt in float and simulate in a local frame around the active area (floating origin), shifting body positions when the origin moves.

---

## 259: Physics cannot run far from the world origin

+++
status: blocked
priority: low
kind: feature
labels: area:physics, effort:l, subtask, large-worlds
milestone: Big-World
created: 2026-11-04T21:10:37Z
updated: 2026-11-23T02:25:52Z
+++

SceneSprocketsPhysics hands world-space Float positions to Jolt. Far from the origin, simulation near the active area loses precision. There is no floating origin or local physics frame around the active area.

A local physics frame alone is not enough: node world transforms are Float (#256), so at 2^20 m a position only changes in 0.125 m steps and bodies would visibly jump when poses are written back. Blocked on #256 and the origin-shift design on #255. Part of #255.

---

## 260: Fast-moving active objects jitter

+++
status: blocked
priority: low
kind: feature
labels: area:physics, effort:m, subtask, large-worlds
milestone: Big-World
created: 2026-11-04T21:10:37Z
updated: 2026-11-23T02:25:52Z
+++

At orbital speeds (several km/s) the active object's coordinates change by kilometers per second, so precision near it degrades and rendering and physics jitter. There is no reference frame that keeps the active object near rest (KSP's Krakensbane).

A moving reference frame needs a world origin that can shift: blocked on #259, #256 and the origin-shift design on #255. Part of #255. Related: #413 (continuous collision for fast bodies).

---

## 261: One depth range cannot hold centimeter parts and planets millions of km away

+++
status: open
priority: low
kind: feature
labels: area:renderer, effort:l, subtask, large-worlds
milestone: Big-World
created: 2026-11-04T21:10:38Z
updated: 2026-11-20T06:32:40Z
+++

Reverse-Z Float depth cannot resolve both nearby parts and very distant bodies in one pass. There is no scaled-space pass or multi-range (nested frusta) rendering. Part of #255. Related: #248 (several viewports or passes in one view).

Options: a scaled-space pass (distant bodies drawn first, scaled toward the camera, then near geometry with cleared depth), or nested frusta (several depth ranges, far to near, one pass each). Either way SceneGraphElement must run several passes.

Open question: scaled space or nested frusta, and how do nodes opt in (per-node flag, by distance, or by category mask)?

---

## 262: Particles use world-space Float matrices

+++
status: blocked
priority: low
kind: bug
labels: area:renderer, effort:m, subtask, large-worlds
milestone: Big-World
created: 2026-11-04T21:19:04Z
updated: 2026-11-23T13:36:40Z
+++

Particles are simulated and stored as world-space Float in MetalSprocketsParticles buffers, so far from the origin they jitter or misplace (at 2^20 m positions resolve only about 0.125 m). Drawing camera-relative alone does not fix it; storage must change, in that package. Left over from #257 (the transform gizmo part is fixed). Part of #255.

Decided (2026-11-23): simulate and store particles relative to each emitter (emitter origin on the CPU, applied camera-relative at draw), independent of #255's decision? Decision: yes; it works with any later #255 choice.

- `2026-11-23T02:52:35Z`: Question 1 (decision): Emitter-relative storage needs MetalSprocketsParticles changes (a per-system origin applied camera-relative at draw, colliders/scene-depth collisions in that space) and a new release. May I implement it in ../MetalSprocketsParticles and commit there, with you pushing and tagging 0.2.0 before adopting it here? Recommended: Yes
- `2026-11-23T13:33:38Z`: Answer 1: File issues
- `2026-11-23T13:36:40Z`: Filed upstream as MetalSprocketsParticles#248 (emitter-relative storage); this issue waits on it and on a release.

---

## 263: Package tools version 6.2 is below SwiftECS's required 6.4

+++
status: closed
priority: low
kind: task
labels: area:scenegraph, effort:s, subtask
created: 2026-11-05T17:23:12Z
updated: 2026-11-05T17:34:51Z
closed: 2026-11-05T17:34:51Z
+++

Part of #250. SwiftECS requires Swift tools 6.4; SceneSprockets declares 6.2, so the package cannot depend on SwiftECS. Raising the version affects all downstream apps.

- `2026-11-05T17:34:51Z`: Tools version 6.4; SwiftECS added as local path dep of SceneSprockets. macOS build + 289 tests pass.

---

## 264: Unknown per-access cost of World-backed node properties

+++
status: closed
priority: low
kind: task
labels: area:scenegraph, subtask, effort:m
depends: 263
created: 2026-11-05T17:23:35Z
updated: 2026-11-05T17:37:32Z
closed: 2026-11-05T17:37:32Z
+++

Part of #250. It is not known whether reading/writing node properties through a SwiftECS World is fast enough for per-frame code that walks nodes, nor whether SwiftECS reports component changes. Both determine whether the World can be the source of truth for node data. Needs measurement against current Node storage.

\- `2026-11-05T17:37:32Z`: Findings (Release build, M-series Mac, 100k nodes/entities, best of 5, float4x4 component):

| Access | ns/op |
|---|---|
| Node.transform read | 25.6 |
| Node.transform write | 135.9 |
| Entity[T] read (random access by handle) | 491.1 |
| Entity.set write, no observer | 1267.8 |
| Entity.set write, 1 observer | 1347.2 |
| world.query read | 19.7 |
| query ComponentRef write, no observer | 47.1 |
| query ComponentRef write, 1 observer | 114.2 |

- Per-entity access through Entity handles is ~19x slower for reads and ~9x slower for writes than Node properties. A Node that forwards each property to world lookups would make tree-walking code much slower.
- Query iteration matches or beats Node property access (reads ~0.8x, writes ~0.35x).

Change events:
- SwiftECS has per-component-type observers: World.observe(T.self) delivers .added/.removed/.changed synchronously. Writes through Entity.set/subscript, ComponentRef.value and system field writes all emit .changed.
- SwiftUI observation is coarse: World is @Observable with one storage revision (MutationCoordinator). Any mutation invalidates every view that read any component. Node today has per-property observation. World.batchingObservation coalesces invalidations.

Benchmark was a temporary test, not committed.

---

## 265: Node cannot be backed by an ECS entity (transform, content, hierarchy)

+++
status: closed
priority: low
kind: feature
labels: area:scenegraph, subtask, effort:l
depends: 264
created: 2026-11-05T17:23:36Z
updated: 2026-11-05T18:22:56Z
closed: 2026-11-05T18:22:56Z
+++

Part of #250, sub-step 1. Node stores transform, content and hierarchy itself. Unresolved: entity<->Node mapping, Node lifetime after entity destruction, and ordered children vs ChildOf. Done when existing tests pass with these parts entity-backed.

\- `2026-11-05T17:37:50Z`: Read SwiftECS's ChildOf/RelationshipStorage and counted Node property use in Sources (worldTransform 119, content 36, transform 23, parent 17, children 12). Punting: three design decisions are not settled, and #264's numbers make the first one costly to get wrong.

1. Source of truth. Entity-handle access is ~19x slower to read and ~9x slower to write than Node properties (#264). Should Node (a) forward every property to the World, (b) keep a cached ComponentRef/column location so each access skips the lookup (this breaks when the entity's archetype changes), or (c) keep its own storage and mirror into the World?
2. Identity and lifetime. Should Node.id become the EntityID? What should a Node do when its entity is destroyed from outside: trap, or report detached and return defaults?
3. Child order. ChildOf keeps children in insertion order (OrderedSet) but has no insert-at or move. Use a sibling-index component, or add ordered insert to SwiftECS?

Unblocker: choose for 1-3 (my suggestion: 1b, Node.id = EntityID with detached state, sibling-index component).

- `2026-11-05T17:40:46Z`: Decisions (per schwa): 1b — Node caches its component storage location and refreshes it when the archetype changes. 2 — Node.id becomes EntityID; a Node whose entity is destroyed elsewhere becomes detached (no parent, default values, no trap). 3 — sibling-index component for child order.
- `2026-11-05T18:07:48Z`: Decision update (per schwa): no private Worlds. A Node keeps local storage until it is attached under a SceneGraph's root. On attach it creates an entity in the graph's World with its own pre-assigned random EntityID and reads/writes through the World. On detach it copies values back to local storage. Needs SwiftECS: public createEntity(id:) and a public structural-change counter.

---

## 266: Direct World writes skip revisions, transactions and observation

+++
status: closed
priority: low
kind: feature
labels: area:scenegraph, subtask, effort:l
depends: 265
created: 2026-11-05T17:23:36Z
updated: 2026-11-05T18:29:21Z
closed: 2026-11-05T18:29:21Z
+++

Part of #250, sub-step 3. Revisions, transactions/undo and @Observable notifications are driven from Node didSet. Writes made directly to the World bypass them, leaving caches, undo and SwiftUI stale.

- `2026-11-05T17:37:57Z`: Punting: blocked by #265. Node data is not stored in the World yet, so no direct World write can skip revisions or observation. Relevant from #264: SwiftECS emits synchronous per-type .changed events from every public write path, and World observation is one coarse revision. Unblocker: the design decisions on #265.

---

## 267: Renderer flatten and culling walk the node tree instead of querying

+++
status: closed
priority: low
kind: enhancement
labels: subtask, effort:l, area:renderer
depends: 266
created: 2026-11-05T17:23:37Z
updated: 2026-11-05T22:54:16Z
closed: 2026-11-05T22:54:16Z
+++

Part of #250, sub-step 2. Flatten/culling traverse the tree. boundsCache and deformationCache live on Node and are not available to ECS queries.

\- `2026-11-05T17:38:01Z`: Punting: blocked by #265 and #266. The renderer can't query the World for transforms, content, bounds or deformation until Node stores them there (#265), and query results can't be trusted until direct writes keep revisions and caches correct (#266). Relevant from #264: query iteration costs about the same as Node property access, so this step looks fast enough. Unblocker: the design decisions on #265.
\- `2026-11-05T18:30:02Z`: Checked what flatten and culling read per node: content and transform (in the World since #265), plus isShown (isVisible/isActive, inherited), inheritedOpacity, pivot, categoryBitMask, lightCategoryBitMask, renderingOrder, skin, skinVertices, morphTargets/morphWeights and mesh/subtree bounds, none of which are in the World. Punting: blocked by #268 (moves those fields), and it needs a design decision. World transform, visibility and opacity depend on ancestors, so a query can only replace the tree walk if something stores those per entity first. Traversal currently costs ~95 ns/node (#270), so speed alone may not justify it. Unblocker: decide whether SceneGraph should keep computed WorldTransform/visibility/opacity components (updated from revisions, and readable by ECS apps), or whether the renderer should keep walking the tree and #267 should close as not needed.
\- `2026-11-05T22:07:56Z`: Update: #268 is done, so every field flatten and culling read is now in the World. The design decision from the previous comment is still open: should SceneGraph keep computed WorldTransform/visibility/opacity components per entity, so the renderer can query them? New input from #270: per-node getters now cost ~280-300 ns per node in traversal (pre-ECS ~100). Reading columns through queries skips most of that, so this is now also the main path to recovering traversal speed. Punting until that decision is made.
\- `2026-11-05T22:17:09Z`: Question 1 (design): Should SceneGraph keep computed WorldTransform, visibility and opacity components per entity, so the renderer (and ECS apps) can query them instead of walking the tree? If not, keep the tree walk and close this. Suggested: yes; it is also the likeliest way to recover traversal speed (#270).
\- `2026-11-05T22:18:31Z`: Answer 1: yes
\- `2026-11-05T22:49:44Z`: Implemented #267-Q1 (yes) in a working copy and measured it; not committed, reverted. Design tried: one NodeWorldStateComponent per entity (world transform, inherited isShown, inherited opacity, depth-first order), dirty-subtree updates from Node.bump, full pass on hierarchy change, flatten by World query sorted by order. All 320 tests passed.

Release, 100k nodes (10k groups of 10), ns/node, back-to-back:
| case | tree walk (current) | World state + query |
| one transform changed | ~293 | ~275-295 |
| root transform changed (all dirty) | ~295 | ~575-595 (1,400 before caching refs) |
| hierarchy changed | ~375 | ~665-700 |

Why: computing world state still needs a tree walk; on top of that each node is written to the World, and the query plus a sort over all entities costs about as much as the old walk. Per-node World reads dominate in both. So this does not speed up rendering, and my earlier suggestion that it would recover #270's cost was wrong.

The other benefit, ECS apps querying world transforms, has no consumer until #269.

- `2026-11-05T22:49:44Z`: Question 1 (decision): Querying world state for rendering measured slower than the tree walk (2x when the root or hierarchy changes, no gain otherwise; see comment). Keep the tree walk for rendering and close this, and add world-state components later with #269 only if ECS apps need them? Suggested: yes.
- `2026-11-05T22:54:16Z`: Answer 1: Yes (per schwa: follow suggestion). Keep the tree walk for rendering; add world-state components with #269 only if ECS apps need them.
- `2026-11-05T22:54:16Z`: Closed per #267-Q1: the renderer keeps the tree walk (World queries measured slower). World-state components may come later with #269 if ECS apps need them.

---

## 268: Remaining node features, archive and clone are not entity-backed

+++
status: closed
priority: low
kind: feature
labels: area:scenegraph, subtask, effort:xl, has-subtasks
depends: 267, 274, 275, 276, 277, 278, 279, 280
created: 2026-11-05T17:23:37Z
updated: 2026-11-05T19:49:24Z
closed: 2026-11-05T19:49:24Z
+++

Part of #250, sub-step 4. Lights, cameras, physics bodies, skin, morph data, particles, audio, LOD, actions/runningActions, archive and clone still use Node storage.

- `2026-11-05T19:12:50Z`: Split (per schwa): #274 shared storage mechanism → #275 skin/morph, #276 physics/LOD, #277 particles/audio, #278 action state, #279 visibility/opacity/masks/pivot/rendering order/label (added to scope) → #280 archive/clone tests. Lights and cameras are already in the World as content (#265). Constraints and subdivision filed separately as #281.
- `2026-11-05T19:49:24Z`: All subtasks closed (#274-#280). Constraints and subdivision were done separately in #281.

---

## 269: No API for sharing a World between SceneGraph and an ECS app

+++
status: closed
priority: low
kind: feature
labels: area:scenegraph, subtask, effort:l
depends: 268
created: 2026-11-05T17:23:38Z
updated: 2026-11-05T23:01:40Z
closed: 2026-11-05T23:01:40Z
+++

Part of #250, sub-step 5. Apps cannot pass their own World to SceneGraph or reach SceneGraph's World. Open: World ownership/lifetime when not owned; several graphs in one World; entities with scene components but no Node; ordering of SceneSprockets systems (actions, constraints, physics, particles) in the app's pipeline. Needs docs.

\- `2026-11-05T17:38:07Z`: Punting: blocked by #265-#268. SceneGraph has no World holding node data yet, so there is nothing to share or hand to an app. The open questions in this issue (World ownership, several graphs in one World, entities without a Node, system ordering) also depend on the identity and source-of-truth decisions on #265. Unblocker: the design decisions on #265.
\- `2026-11-05T22:08:10Z`: Punting: the ownership/lifetime questions in this issue are still open, and they decide the API shape. Concrete questions:
1. First step: expose SceneGraph.world (read/write) and make the Node*Component types public under their current names? Direct writes still have gaps: #271 destroy, #272 animation, #273 hierarchy.
2. SceneGraph(world:) for an app-owned World: should SceneGraph hold it strongly (it lives as long as any graph using it) or weakly (app must keep it alive)?
3. Several graphs in one World: tag entities with a scene-membership component holding the graph's root EntityID?
4. Entities with Node components but no Node: ignore them (suggested), or create Nodes lazily?
5. System ordering: leave actions/constraints/particles/physics as SceneGraph methods the app calls (today), or register them as SwiftECS systems in the World's pipeline?

My suggestions: 1 yes, but only after #271/#273 are decided; 2 strong; 3 yes; 4 ignore; 5 keep methods for now.

- `2026-11-05T22:17:09Z`: Question 1 (decision): Expose SceneGraph.world and make the Node*Component types public now, or wait until #271 and #273 are decided? Suggested: wait.
- `2026-11-05T22:17:09Z`: Question 2 (decision): For SceneGraph(world:) with an app-owned World, should the graph hold the World strongly or weakly? Suggested: strongly.
- `2026-11-05T22:17:10Z`: Question 3 (design): Several graphs in one World: tag each entity with a component holding its graph's root EntityID? Suggested: yes.
- `2026-11-05T22:17:10Z`: Question 4 (decision): Entities that have Node components but no Node (created by the app): ignore them, or create Nodes for them lazily? Suggested: ignore.
- `2026-11-05T22:17:11Z`: Question 5 (decision): Actions, constraints, particles and physics: keep them as SceneGraph methods the app calls, or register them as SwiftECS systems in the World's pipeline? Suggested: keep the methods for now.
- `2026-11-05T22:18:39Z`: Answer 1: wait
- `2026-11-05T22:18:53Z`: Answer 2: strongly
- `2026-11-05T22:18:59Z`: Answer 3: sure
- `2026-11-05T22:19:06Z`: Answer 4: ignore
- `2026-11-05T22:19:13Z`: Answer 5: yes

---

## 270: Node creation, writes and traversal are slow for large scenes

+++
status: open
priority: low
kind: enhancement
labels: area:scenegraph, effort:m, subtask
milestone: Big-World
depends: 265
created: 2026-11-05T18:22:50Z
updated: 2026-11-23T02:14:51Z
+++

Nodes in a scene graph store their fields in the SwiftECS World (#265). Per-node costs are fine for the scenes the demos and glTF samples use (hundreds to a few thousand nodes) but too high for large or heavily animated scenes.

Measured 2026-11-19, Tests/SceneSprocketsTests/NodePerformanceBenchmark.swift (SCENESPROCKETS_BENCHMARK=1, Release, M5 Max, High Power Mode, 100k nodes, two runs). ns per node; lower is faster:

| | Now | 2026-11-06 | Before ECS |
|---|---|---|---|
| Traversal | ~141 | ~142 | ~100 |
| Read | ~51 | ~38 | ~30 |
| Write | ~242 | ~192 | ~180 |
| Flatten | ~170 | - | - |
| Create + attach | ~13,400 | - | - |

What that costs at 120 Hz (8.3 ms per frame):
- Write: 1,000 nodes per frame ~0.24 ms; 10,000 ~2.4 ms.
- Read: 10,000 ~0.5 ms.
- Traversal: 10,000 nodes ~1.4 ms per traversal.
- Create + attach: 1,000 nodes ~13 ms; 100,000 ~1.3 s.

Findings:
- Write and read are 25-35% slower than on 2026-11-06; cause unknown.
- Observation (Node is @Observable) is not the main cost: with access/withMutation removed, write was 218-234 ns (from ~242). The rest is the SwiftECS store write, didChangeInWorld bookkeeping and the Transform3D update; not yet split.
- Create + attach (~13 us per node) is the largest per-node cost and was not measured before.
- Low Power Mode runs are ~30% slower across the board; measure in High Power Mode.
- Teardown dominates create + attach (2026-11-22, 20k nodes: ~21 us/node, of which ~16-17 us is dropping the SceneGraph). Detach copies 25 world fields back to local storage at ~600 ns each (~14.5 us/node): fields never read have no cached ComponentRef, so each copy does a full World lookup. Destroying entities is ~1.7 us/node.

Open questions:
- How to cut teardown: (a) a SwiftECS API that exports a whole entity row in one lookup, (b) skip copy-back for nodes not referenced outside the graph, or (c) keep the World alive while detached nodes point into it? Proposed: (a); it also speeds clone and archive.
- What targets close this issue? Proposed: teardown under 2 us/node, create + attach under 5 us/node, read/write/traversal back to the 2026-11-06 numbers.

---

## 271: Node keeps its parent after its entity is destroyed outside the scene graph

+++
status: closed
priority: low
kind: bug
labels: area:scenegraph, effort:s, subtask
depends: 265
created: 2026-11-05T18:22:50Z
updated: 2026-11-05T22:40:32Z
closed: 2026-11-05T22:40:32Z
+++

Part of #250. Decision on #265: a Node whose entity is destroyed from outside becomes detached with no parent and default values. After #265 it gets default values and no entity, but it stays in its parent's children and keeps its parent, so traversal still visits it.

Repro: make a graph with root and child; destroy the child's entity via graph.world; child.parent is still root and root.children still contains child.

\- `2026-11-05T18:27:51Z`: Also: destroying a node's entity emits no component .removed events, so the scene graph revision does not change either; renderer caches keep showing the node until something else bumps the revision.
\- `2026-11-05T19:36:37Z`: Tried: a test (destroy a middle child's entity via graph.world; expect child.parent == nil, root.children without it, a structure revision bump, and the grandchild's entity gone) fails all 6 checks. Then made SwiftECS's removeEntity emit .removed component events, so SceneGraph could react. Reverted: SwiftECS deliberately does not do that. 'entity lifecycle changes notify storage without synthesizing component events' (MutationBoundaryTests) and 2 other tests fail with it.

Punting: SceneGraph has no cheap, eager way to learn that an entity was destroyed. It only notices on the node's next read, and pruning the tree from inside a getter (often during traversal or a SwiftUI update, see #212) is unsafe. Scanning all nodes on every structuralRevision change costs O(n) per structural edit.

Unblocker: OK to add an entity-level destroy observer to SwiftECS (e.g. World.observeDestroyed { entityID in ... }), separate from component events, so the existing design stays? Or accept lazy detection plus a pruning pass at a safe point (e.g. start of SceneGraph.advanceActions / each frame)?

- `2026-11-05T22:17:07Z`: Question 1 (decision): Should SwiftECS get an entity-destroy event (separate from component events) so SceneGraph can remove a node from the tree when its entity is destroyed elsewhere? If not, SceneGraph would detect it lazily and prune at a safe point each frame. Suggested: add the event.
- `2026-11-05T22:19:38Z`: Answer 1: yes

---

## 272: Direct World writes to node transforms are not animated by Transaction.animate

+++
status: closed
priority: low
kind: feature
labels: area:scenegraph, effort:m, subtask
depends: 266
created: 2026-11-05T18:27:51Z
updated: 2026-11-05T22:37:15Z
closed: 2026-11-05T22:37:15Z
+++

Part of #250. Inside SceneGraph.Transaction.animate, Node setters record the old transform so it can animate. Writing NodeTransformComponent directly to the graph's World inside the block changes the value at once with no animation. SwiftECS's change event only carries the new value.

- `2026-11-05T22:07:27Z`: Looked at the event path. Punting: needs a design decision. Animating a direct World write needs the old value, and SwiftECS's ComponentEvent.changed carries only the new one. Options: (a) add the old value to SwiftECS change events (breaking public API, affects every observer); (b) keep a per-node copy of each field just for this, which brings back the duplicated storage #250 removes; (c) decide direct World writes are not implicitly animated (simulation code usually does not want it), document it on Transaction.animate and close this. My suggestion is (c). Which one?
- `2026-11-05T22:17:08Z`: Question 1 (decision): Should direct World writes inside Transaction.animate be animated? That needs old values in SwiftECS change events (breaking) or a per-node copy of every field. Suggested: no; document it on Transaction.animate and close this.
- `2026-11-05T22:19:47Z`: Answer 1: no
- `2026-11-05T22:37:15Z`: Closed per #272-Q1 (no): direct World writes are not animated; documented on Transaction.animate.

---

## 273: Direct ChildOf or sibling-index edits in the World do not change the node tree

+++
status: closed
priority: low
kind: feature
labels: area:scenegraph, effort:m, subtask
depends: 266
created: 2026-11-05T18:27:51Z
updated: 2026-11-05T22:58:03Z
closed: 2026-11-05T22:58:03Z
+++

Part of #250. The node tree owns the hierarchy and copies it into the World as ChildOf and SiblingIndexComponent. Changing either directly in the World leaves Node.parent and Node.children as they were, so rendering and traversal ignore the edit. SwiftECS has no events for relationship changes.

\- `2026-11-05T22:07:42Z`: Checked SwiftECS: relationship edits (setParent, addRelationship, removeRelationship) emit no events, so SceneGraph cannot learn of a direct ChildOf change. SiblingIndexComponent edits do emit .changed, but applying them needs a rule for duplicate or out-of-range indices.

Punting: needs design decisions, related to #271. Options: (a) add relationship-change and entity-destroy observers to SwiftECS (one decision for both #271 and #273), then sync the node tree from them, with the rule 'sort children by sibling index, ties keep their current order'; (b) declare the World's ChildOf and SiblingIndexComponent a read-only mirror of the node tree, document it for ECS apps (#269), and close this. Which one?

- `2026-11-05T22:17:08Z`: Question 1 (decision): Should SwiftECS get relationship-change events so direct ChildOf edits update the node tree? If not, ChildOf and SiblingIndexComponent become a read-only copy of the node tree, documented for ECS apps. Suggested: add the events, together with #271's destroy event.
- `2026-11-05T22:17:08Z`: Question 2 (design): If direct edits are synced: when sibling indices clash or are out of range, sort children by index with ties keeping their current order?
- `2026-11-05T22:19:54Z`: Answer 1: yes
- `2026-11-05T22:20:01Z`: Answer 2: unsure
- `2026-11-05T22:54:16Z`: Q2 decided (per schwa: follow suggestion): sort children by sibling index, ties keep their current order; a direct ChildOf edit places the child last among its new siblings.

---

## 274: Each World-backed node property repeats its own storage code

+++
status: closed
priority: low
kind: task
labels: area:scenegraph, subtask, effort:m
depends: 266
created: 2026-11-05T19:12:42Z
updated: 2026-11-05T19:34:36Z
closed: 2026-11-05T19:34:36Z
+++

Part of #268. localTransform and content each have their own component type, getter, setter (local storage vs ComponentRef, writeFromNode, Observation, revision bump) and change handling in NodeStore. Moving more fields to the World would copy that per field.

Acceptance: transform and content use one shared mechanism; adding a field needs only its component and a short declaration; existing tests pass.

---

## 275: Skin and morph data are not stored in the World

+++
status: closed
priority: low
kind: feature
labels: area:scenegraph, subtask, effort:m
depends: 274
created: 2026-11-05T19:12:42Z
updated: 2026-11-05T19:44:54Z
closed: 2026-11-05T19:44:54Z
+++

Part of #268. skin, skinVertices, morphTargets and morphWeights live on Node. ECS apps cannot read or change them through the graph's World.

Acceptance: these fields are in the World for nodes in a graph; direct World writes bump the right revision; morphWeights implicit animation (Transaction) still works through the Node API; existing skin/morph tests pass.

---

## 276: Physics bodies and levels of detail are not stored in the World

+++
status: closed
priority: low
kind: feature
labels: area:scenegraph, subtask, effort:s
depends: 274
created: 2026-11-05T19:12:42Z
updated: 2026-11-05T19:42:17Z
closed: 2026-11-05T19:42:17Z
+++

Part of #268. physicsBody and levelsOfDetail live on Node.

Acceptance: both are in the World for nodes in a graph; direct World writes bump the structure revision; physics and LOD tests pass.

---

## 277: Particle systems and audio players are not stored in the World

+++
status: closed
priority: low
kind: feature
labels: area:scenegraph, subtask, effort:s
depends: 274
created: 2026-11-05T19:12:42Z
updated: 2026-11-05T19:43:41Z
closed: 2026-11-05T19:43:41Z
+++

Part of #268. particleSystems and audioPlayers (arrays of shared objects) live on Node.

Acceptance: both are in the World for nodes in a graph; clone still shares particle systems and does not copy audio players; particle and audio tests pass.

---

## 278: Action state is not stored in the World

+++
status: closed
priority: low
kind: feature
labels: area:scenegraph, subtask, effort:m
depends: 274
created: 2026-11-05T19:12:42Z
updated: 2026-11-05T19:46:07Z
closed: 2026-11-05T19:46:07Z
+++

Part of #268. runningActions and actionSpeed live on Node, so an ECS app cannot see or drive a node's actions.

Acceptance: both are in the World for nodes in a graph; actions keep running when a node moves inside a graph; action tests pass.

---

## 279: Visibility, opacity, masks, pivot, rendering order and label are not stored in the World

+++
status: closed
priority: low
kind: feature
labels: area:scenegraph, subtask, effort:m
depends: 274
created: 2026-11-05T19:12:43Z
updated: 2026-11-05T19:40:58Z
closed: 2026-11-05T19:40:58Z
+++

Part of #268 (added to its scope per schwa). isVisible, isActive, opacity, pivot, categoryBitMask, lightCategoryBitMask, renderingOrder and label live on Node. Flatten and culling (#267) need these.

Acceptance: these fields are in the World for nodes in a graph; direct World writes bump the same revision the Node setters do; existing tests pass.

---

## 280: Archive and clone are untested for nodes in a graph

+++
status: closed
priority: low
kind: task
labels: area:scenegraph, subtask, effort:s
depends: 275, 276, 277, 278, 279
created: 2026-11-05T19:12:43Z
updated: 2026-11-05T19:49:16Z
closed: 2026-11-05T19:49:16Z
+++

Part of #268. Archive and clone go through Node's public properties and are tested with nodes outside a graph. After the fields move to the World, nodes inside a graph are not covered.

Acceptance: tests archive and clone subtrees that are in a graph, including one with app components on its entities; any bug found is fixed.

---

## 281: Constraints and subdivision are not stored in the World

+++
status: closed
priority: low
kind: feature
labels: area:scenegraph, effort:m
depends: 274
created: 2026-11-05T19:12:43Z
updated: 2026-11-05T19:48:17Z
closed: 2026-11-05T19:48:17Z
+++

Part of #250. constraints (and their accelerationStates) and subdivisionLevel/subdivisionBase live on Node. Not covered by #268's subtasks.

---

## 282: SwiftECS is a local path dependency, so SceneSprockets does not build elsewhere

+++
status: closed
priority: medium
kind: task
labels: area:scenegraph, effort:s
created: 2026-11-05T23:02:28Z
updated: 2026-11-06T04:47:21Z
closed: 2026-11-06T04:47:21Z
+++

Package.swift depends on SwiftECS with .package(path: "../../Current/SwiftECS"). The SwiftECS changes SceneSprockets needs (#263-#281, SwiftECS #46-#49) are committed only locally; SwiftECS has no pushed release tag. Any other checkout, including CI, fails to resolve the package. Related: #250.

- `2026-11-06T04:47:21Z`: Fixed: Package.swift depends on https://github.com/schwa/SwiftECS, upToNextMinor from 0.1.0 (resolves 0.1.1).

---

## 283: Node access performance has no reproducible benchmark

+++
status: closed
priority: low
kind: task
labels: area:scenegraph, effort:m
created: 2026-11-05T23:08:55Z
updated: 2026-11-06T00:25:58Z
closed: 2026-11-06T00:25:58Z
+++

Node and scene graph performance since the ECS port (#250, #270) was measured only with temporary test files, which were deleted. There is no permanent benchmark to compare changes against, or for an autoresearch loop to optimize.

Metrics used so far (Release, 100k nodes, ns per node):

| Metric | What it represents | Current | Before ECS |
|---|---|---|---|
| Flatten after one transform change | per-frame render prep while animating | ~280-300 | ~300 |
| Traversal (graph.visit) | simulation passes (actions, constraints, particles) | ~280-300 | ~100 |
| Attached transform read | per-property cost | ~100-140 | ~30 |
| Attached transform write | animation and physics writes | ~500-700 | ~180 |
| Create + attach | loading and adding nodes | ~9,700 | not measured |

Noise: back-to-back runs of the same code on the development machine varied by 30-40%, larger than many of the differences being measured.

Related: #270.

- `2026-11-06T00:25:58Z`: Fixed by 'Add a node performance benchmark (#283)': NodePerformanceBenchmark.swift, SCENESPROCKETS_BENCHMARK=1, Release, run alone.

---

## 284: No DocC catalog for SceneSprockets

+++
status: closed
priority: medium
kind: documentation
labels: release, area:docs, effort:l
created: 2026-11-06T18:01:40Z
updated: 2026-11-07T00:29:14Z
closed: 2026-11-07T00:29:14Z
+++

The package has no Documentation.docc catalog: no landing page, no articles, no topic groups. Usage docs live in README.md and Documentation/Features.md, which DocC does not build. The other products (SceneSprocketsBlinnPhong, SceneSprocketsPBR, SceneSprocketsPhysics, SceneSprocketsAudio, SceneSprocketsGizmos, SceneSprocketsShaderMaterial) have no documentation landing pages either. SwiftECS has a catalog with a landing page and GettingStarted, Systems, Relationships, Observation, ParallelSystems and Performance articles.

- `2026-11-07T00:29:14Z`: Fixed: Documentation.docc catalogs for all seven targets. SceneSprockets has a landing page with curated topic groups and five articles (Getting Started, Rendering, Animation, Change Tracking and Queries, Working with the World), taken from the old Documentation/Usage.md, which is removed. The other six products have landing pages with an overview and topics. just check-docs (warnings as errors) passes; article code samples compiled in a temporary test file. README links point at the articles (all paths checked); the demo-test notes moved to Demo/Packages/SceneSprocketsDemos/README.md.

---

## 285: Documentation is not published and DocC warnings are not checked

+++
status: closed
priority: medium
kind: task
labels: release, area:docs, area:ci, effort:s
created: 2026-11-06T18:01:40Z
updated: 2026-11-06T18:12:05Z
closed: 2026-11-06T18:12:05Z
+++

No workflow builds the DocC documentation or publishes it to GitHub Pages, and nothing fails on DocC warnings (broken symbol links, missing parameter docs). SwiftECS has docc.yml (Pages) and docc-check.yml (warnings as errors).

- `2026-11-06T18:12:05Z`: Fixed: added swift-docc-plugin, .github/workflows/docc-check.yml (DocC with warnings as errors on push/PR) and .github/workflows/docc.yml (publish to GitHub Pages on main). Both build one combined archive for all seven library targets; documentation/ lists the modules and the Pages root redirects there. Verified locally: both command lines exit 0 with zero DocC warnings. Not verified on GitHub: the workflows pin Xcode 27.2 because Package.swift needs tools 6.4 (#291); whether macos-26 runners have it is unchecked. Pages must be enabled in the repo settings (source: GitHub Actions).

---

## 286: No CI

+++
status: closed
priority: high
kind: task
labels: release, area:ci, effort:m
created: 2026-11-06T18:01:40Z
updated: 2026-11-07T00:55:37Z
closed: 2026-11-07T00:55:37Z
+++

No GitHub Actions workflow builds or tests the package, the demos or Composer, or runs SwiftLint. SwiftECS has swift.yml and xcode.yml, generated by 'xcb ci generate --warnings-as-errors'.

- `2026-11-07T00:55:37Z`: Fixed: swift.yml (SwiftLint --strict; package build and tests with warnings as errors; Composer support tests) and xcode.yml (demo app for macOS, iOS and visionOS; Composer app for macOS), generated with 'xcb ci generate --xcode 27.2 --warnings-as-errors' plus a hand-added Composer job and test step. Verified locally: all of those pass. Fixes needed on the way: visionOS build failed (Ray3D ambiguous with the Spatial framework in TransformGizmo), test warnings (deprecated reversedDepth, unused values, a redundant #require, an always-true 'is') and leftover try after the Composer lint change. Not verified on GitHub: that macos-26 runners have Xcode 27.2, and that the GPU tests run on the runner VM's GPU.

---

## 287: Demos test catalogMatchesAppAndIDsAreUnique fails

+++
status: closed
priority: medium
kind: bug
labels: release, area:demo, area:ci, effort:s
created: 2026-11-06T18:01:40Z
updated: 2026-11-06T18:08:07Z
closed: 2026-11-06T18:08:07Z
+++

The SceneSprocketsDemos test catalogMatchesAppAndIDsAreUnique fails on main. CI that runs the demo tests will be red.

- `2026-11-06T18:08:07Z`: Fixed: the test was stale. SceneGraphDemos.all appends TreeAppreciatorDemoView (a custom DemoView, not a catalog Demo) after the catalog. The test now checks that the app lists the catalog demos first, in order, and that all app IDs are unique.

---

## 288: No root SwiftLint config and existing lint violations

+++
status: closed
priority: medium
kind: task
labels: release, area:ci, effort:m
created: 2026-11-06T18:01:40Z
updated: 2026-11-06T23:23:01Z
closed: 2026-11-06T23:23:01Z
+++

Only Demo/ and SceneSprocketsComposer/ have .swiftlint.yml; the library sources and tests have no config. The demos report about 163 violations. 'swiftlint --strict' as run in SwiftECS's CI would fail.

- `2026-11-06T23:23:02Z`: Fixed for the root package and the demos: root .swiftlint.yml (strict only_rules for Sources/ and Tests/, excludes Demo/ and SceneSprocketsComposer/, which keep their own configs), Tests/.swiftlint.yml relaxing force unwrap/cast, optional collections, identical operands, indentation (inline JSON) and prefer_key_path (#expect cannot expand key paths to rethrowing functions). Demo/.swiftlint.yml now excludes build output and turns off size and naming rules. swiftlint --strict is clean in both. Composer's 255 violations are split out as #296.

---

## 289: No Swift Package Index config

+++
status: closed
priority: low
kind: task
labels: release, area:docs, effort:xs
created: 2026-11-06T18:01:41Z
updated: 2026-11-06T18:12:50Z
closed: 2026-11-06T18:12:50Z
+++

There is no .spi.yml, so Swift Package Index would not link to the hosted docs or know which targets to document.

- `2026-11-06T18:12:50Z`: Fixed: .spi.yml links Swift Package Index to the GitHub Pages docs (https://schwa.github.io/SceneSprockets/documentation/, the combined archive from #285), like SwiftECS.

---

## 290: No Justfile for docs preview and check

+++
status: closed
priority: low
kind: task
labels: release, area:docs, effort:xs
created: 2026-11-06T18:01:41Z
updated: 2026-11-06T18:33:27Z
closed: 2026-11-06T18:33:27Z
+++

There is no Justfile with recipes to preview the docs and build them with warnings as errors, as SwiftECS has (preview-docs, check-docs).

- `2026-11-06T18:33:27Z`: Fixed: Justfile with preview-docs (target parameter, default SceneSprockets) and check-docs (combined archive for all seven library targets, warnings as errors; same command as the DocC Check workflow). Verified: check-docs exits 0; preview-docs serves documentation/scenesprockets (HTTP 200 on localhost:8080).

---

## 291: Swift tools version does not match the documented requirement

+++
status: closed
priority: medium
kind: bug
labels: release, area:scenegraph, effort:s
created: 2026-11-06T18:01:41Z
updated: 2026-11-06T22:15:37Z
closed: 2026-11-06T22:15:37Z
+++

Package.swift declares swift-tools-version 6.4, but README.md says Swift 6.2. Either the README is wrong or users on Swift 6.2 cannot resolve the package. SwiftECS lowered its tools version to 6.2 for release.

- `2026-11-06T18:08:36Z`: Tried to resolve. Findings: the manifest uses no 6.4-only features; all direct dependencies declare tools 6.2 or lower (transitive swift-collections resolves a 6.4 release, but older releases support 6.2); no code gates on compiler 6.3/6.4 or OS 27. Punting: this machine has only Swift 6.4.x toolchains (Xcode 27.2, 27.3 beta, swift-6.4.1), so I cannot check that the sources compile with Swift 6.2, and which version to support is a product decision. Unblocker: decide whether the release supports Swift 6.2 (lower tools to 6.2 and verify on Xcode 26.x, e.g. via CI from #286) or requires 6.4 (change the README).
- `2026-11-06T22:15:38Z`: Fixed per user: swift-tools-version lowered to 6.2 to match the README; the package is still built with the Swift 6.4 compiler. Root package builds with 0 warnings, 327 tests pass, demos build, check-docs passes. DocC workflow comments updated (they still pin Xcode 27.2).

---

## 292: README is not ready for a public release

+++
status: closed
priority: medium
kind: documentation
labels: release, area:docs, effort:m
created: 2026-11-06T18:01:41Z
updated: 2026-11-07T00:19:09Z
closed: 2026-11-07T00:19:09Z
+++

README.md has no screenshot, no installation snippet (.package(url:...)), no feature list linking to docs, and no docs link. It links MetalSprocketsPBR as ../MetalSprocketsPBR, which is broken on GitHub. Much of the README is detailed usage that would belong in DocC. SwiftECS's README is a short pitch, captioned screenshot, linked feature list, requirements, install snippet, short usage, docs link and license.

- `2026-11-07T00:19:09Z`: Fixed: README rewritten after SwiftECS's: pitch, captioned Gears screenshot (Images/gears.png), feature list linked to the DocC pages (paths checked against a local build), requirements, install snippet, product table, a short compiled usage sample, demos, limitations, docs link, license. Broken ../MetalSprocketsPBR link removed. Detailed usage moved to Documentation/Usage.md (until the DocC catalog, #284); two stale claims fixed there (fade actions and IK exist). The install snippet assumes the first tag is 0.1.0 (#295).

---

## 293: Docs are not written in Simple English

+++
status: closed
priority: low
kind: documentation
labels: release, area:docs, effort:m
created: 2026-11-06T18:01:41Z
updated: 2026-11-07T15:11:02Z
closed: 2026-11-07T15:11:02Z
+++

The README, Documentation/Features.md and any new DocC articles have not been reviewed against the Simple English (ASD-STE100) rules used for SwiftECS's docs.

- `2026-11-07T15:11:02Z`: Fixed: README, CHANGELOG, demo package README, the Features.md intro, and all DocC pages reviewed against the simple-english skill (pragmatic mode): sentences at most 25 words, no should/may/might/could/would, no semicolons outside code, passive voice with a known agent made active, conditions before commands, one instruction per sentence, American spelling (modeled). The Features.md tables were not rewritten; their content is out of date (save/load, debug views, gizmos and the ECS are listed as missing). just check-docs passes.

---

## 294: Unused code has not been checked before release

+++
status: closed
priority: low
kind: task
labels: release, area:scenegraph, effort:s
created: 2026-11-06T18:01:42Z
updated: 2026-11-06T18:36:42Z
closed: 2026-11-06T18:36:42Z
+++

There is no Periphery config, and the public API has not been checked for unused or leftover declarations. SwiftECS has a .periphery.yml.

- `2026-11-06T18:36:42Z`: Fixed: .periphery.yml (retain public, assign-only properties and protocol func params; report only Sources/ and Tests/), with the two-step scan command for Swift Build in a comment. Removed two unused imports (SceneSprocketsAudio in Node.swift, SceneSprocketsBlinnPhong in FlattenTests.swift). Other findings were false positives: Hashable cache-key and GPU-layout properties, public protocol parameters, and SwiftUI @State twoFingerClaim (periphery:ignore). The scan now reports no unused code. Dependency checkouts also have findings; not ours, not changed.

---

## 295: No release tag or release notes

+++
status: closed
priority: medium
kind: task
labels: release, effort:s
created: 2026-11-06T18:01:42Z
updated: 2026-11-11T16:14:11Z
closed: 2026-11-11T16:14:11Z
+++

SceneSprockets has no version tag and no release notes, so SwiftPM users cannot depend on a version, and there is no summary of what the first release contains.

- `2026-11-06T18:12:40Z`: Release notes added in CHANGELOG.md under 'Unreleased' (products, features, link to README limitations). Left open: the version number and the git tag are for the user to choose and create; when tagging, rename 'Unreleased' to the version. Also noticed Documentation/Features.md is stale: save/load (SceneArchive), debug views and gizmos (SceneSprocketsGizmos) are marked not done, and the entity-component system is struck through although nodes now live in a SwiftECS World. The notes follow the code, not that table.
- `2026-11-11T16:14:11Z`: Tags 0.0.1-0.0.3 now exist (created by the user). CHANGELOG.md: the first-release notes are under 0.0.1, with sections for 0.0.2 and 0.0.3 from the commit log, and Unreleased lists the changes since 0.0.3. No tags were created or pushed by the agent.

---

## 296: SceneSprocketsComposer has 255 SwiftLint violations

+++
status: closed
priority: medium
kind: task
labels: release, area:composer, area:ci, effort:m
created: 2026-11-06T23:22:52Z
updated: 2026-11-07T00:08:46Z
closed: 2026-11-07T00:08:46Z
+++

Linting SceneSprocketsComposer/ with its own .swiftlint.yml reports 255 violations, so 'swiftlint --strict' fails there. Largest groups: sorted_enum_cases 40, vertical_whitespace_between_cases 34, discouraged_optional_collection 34, explicit_enum_raw_value 30, variable_shadowing 20, discouraged_default_parameter 18, multiline_arguments 10, and size rules (function_parameter_count, closure_body_length, file_length, cyclomatic_complexity, type_body_length). The root package and the demos lint clean (#288).

- `2026-11-07T00:08:46Z`: Fixed pragmatically: turned off burden rules in Composer's config (enum case order and raw values, blank lines between cases, default parameters, optional collections/booleans, shadowing, multiline arguments, empty blocks, size rules, redundant_discardable_let), ran --fix, added accessibility labels to the visibility/lock icons and hid the decorative CPU icon. swiftlint --strict is clean; Composer builds with 0 warnings; 52 support tests pass.

---

## 297: A test writes past a texture's width (AGX 'Region width OOB' assertion)

+++
status: closed
priority: low
kind: bug
labels: area:renderer, effort:s
created: 2026-11-07T00:55:29Z
updated: 2026-11-07T15:07:41Z
closed: 2026-11-07T15:07:41Z
+++

Running the SceneSprockets test suite prints, twice:

AGX: Texture read/write assertion failed: (xoffset + width) <= ALIGNGRAN_NPOT(getViewLevelWidth(mipmapLevel), block_width) && "Region width OOB"

All tests pass. Tests run in parallel, so the log does not show which test triggers it; it appears near nonReceiversAreNotDarkened, blinnPhongSkinnedBoxFollowsJoint, textShapeHasUnitNormals and ambientOcclusionDarkensContactsOnly. Seen with Xcode 27.2 on Apple silicon.

- `2026-11-07T15:07:41Z`: Fixed: a test bug, not a renderer bug. ambientOcclusionDarkensContactsOnly read its 'open floor' point [2, 0, 2], which projects to pixel (72, 56), outside the 64x64 texture; getBytes then read out of bounds (the AGX assertion), and the test's second expectation compared garbage. pixel() now requires the pixel to be inside the texture, and the open point is [1.5, 0, 1.5]. The full suite runs with no AGX assertion.

---

## 298: Blinn-Phong and ShaderMaterial deform morph targets and skins on the CPU every frame

+++
status: closed
priority: low
kind: enhancement
labels: area:renderer, effort:l
created: 2026-11-07T15:41:12Z
updated: 2026-11-11T16:21:16Z
closed: 2026-11-11T16:21:16Z
+++

The PBR renderer deforms morph targets and skins on the GPU. Blinn-Phong and ShaderMaterial meshes are deformed on the CPU each frame (SceneGraph.MeshEntry.deformed(revision:)), which is slow for large meshes. Listed under Limitations in the README.

- `2026-11-07T16:22:50Z`: Autonomous run: scoped, not changed. Design that fits the renderer: a compute pre-pass in SceneGraphElement that, for each morphed or skinned mesh entry drawn by a CPU-deforming renderer, writes deformed positions and normals into an output vertex buffer with the mesh's layout (one per frame in flight, like the shadow map slots), from the rest buffers, GPU morph-delta buffers (cached per node) and the skin influence buffer the shadow pass already builds (Shadows.swift caster .skinned) plus joint matrices. A QueueBarrier(after: .dispatch, before: .vertex) orders it before the scene pass. Blinn-Phong, ShaderMaterial and the debug view then draw the GPU-deformed mesh; hit testing keeps the CPU path. Punting: it is a renderer-wide change with frames-in-flight synchronization (the class of bug behind #59 and #242, which only shows live), and it adds per-frame GPU memory (deformed vertex buffers x frames in flight). Unblocker: approve this design (or prefer skinning in the Blinn-Phong vertex shader instead, which avoids extra buffers but leaves ShaderMaterial on the CPU).
- `2026-11-07T16:59:56Z`: Question 1 (decision): Approve the GPU compute pre-pass design for deforming Blinn-Phong and ShaderMaterial meshes (one output buffer per frame in flight), or prefer skinning in the Blinn-Phong vertex shader (cheaper, but ShaderMaterial stays on the CPU)?
- `2026-11-07T23:24:12Z`: Answer 1: approved pre-pass
- `2026-11-11T16:21:17Z`: Implemented the approved compute pre-pass: SceneGraphElement deforms morphed/skinned meshes of Blinn-Phong, ShaderMaterial and debug-view materials into per-node vertex buffer copies (3 slots, one per frame in flight), with a producer barrier before vertex/dispatch work. Hit tests and shadow casters with active morph targets still use the CPU path (skinned casters were already GPU). Not verified live in the app; test gpuDeformationMatchesCPU checks GPU output equals the CPU path.

---

## 299: Lights beyond 8 shadow map slices cast no shadow

+++
status: closed
priority: low
kind: enhancement
labels: area:renderer, effort:m
milestone: Rendering
created: 2026-11-07T15:41:12Z
updated: 2026-11-20T06:32:25Z
closed: 2026-11-20T06:26:12Z
+++

SceneGraphShadows has 8 shadow map slices: a directional or spot light takes one, a point light six. Lights that do not fit cast no shadow; SceneGraphShadows.droppedLightCount counts them (#68). A scene with two point lights already loses one light's shadows. Listed under Limitations in the README.

- `2026-11-07T16:18:08Z`: Autonomous run: scoped, not changed. The 8 is a fixed array size in shader uniforms in three places: BlinnPhong.h (sliceViewProjections[8]), ShadowMask.h (SCENE_SHADOW_MAX_SLICES 8), and MetalSprocketsPBR's PBRShaderTypes.h (kPBRMaxShadowSliceCount 8). Raising it here alone would leave PBR at 8, so a fix needs a MetalSprocketsPBR change and release too (the depth array texture also grows with it: 2048x2048 depth32 is 16 MB per slice per frame in flight). Punting: cross-package, and two decisions are yours: (1) the new limit (16? configurable on SceneGraphShadows?), and (2) which lights get shadows when they still do not fit (today: first come, first served; alternatives: brightest, or nearest to the camera).
- `2026-11-07T16:59:55Z`: Question 1 (decision): What should the shadow slice limit be: a fixed 16, or configurable on SceneGraphShadows? (Needs the same change in MetalSprocketsPBR.)
- `2026-11-07T16:59:56Z`: Question 2 (decision): When lights still do not fit, which get shadows: first come first served (today), brightest, or nearest to the camera?
- `2026-11-16T21:25:11Z`: Answer 1: Configurable
- `2026-11-16T21:25:34Z`: Answer 2: Configurable
- `2026-11-20T06:26:12Z`: Shadows.maximumSliceCount (default 8, up to Shadows.sliceCountLimit = 32) and Shadows.lightPriority (.sceneOrder, .brightest, .nearestToCamera), per the answers to both questions. The shadow map only allocates slices that lights use.

---

## 300: ShaderMaterial meshes get every light's shadow, not only the lights that light them

+++
status: closed
priority: low
kind: bug
labels: area:renderer, effort:m
created: 2026-11-07T15:41:12Z
updated: 2026-11-11T16:10:52Z
closed: 2026-11-11T16:10:52Z
+++

Blinn-Phong and PBR sample each light's shadow while shading (#102), so a light darkens only what it lights. ShaderMaterial meshes are darkened afterwards by a screen-space pass that applies all lights' shadows together, so a shadow from one light also darkens areas that other lights light. Listed under Limitations in the README.

- `2026-11-07T16:01:17Z`: Autonomous run: scoped, not changed. ShaderMaterial gets no lights and no shadow data (ShaderMaterial.h has only ShaderMaterialTransforms), so its lighting is whatever the user's shader does, and the renderer cannot know which lights affect a pixel. Per-light shadows therefore need new API: pass the lights and the shadow map (slices, matrices, comparison sampler) to shader materials, add a sampling helper to ShaderMaterial.h, and let a ShaderMaterial opt into in-shader shadows (as SamplesShadowsInShader does for Blinn-Phong and PBR), keeping the screen-space mask for materials that do not. Punting: that is an API design decision. Question: should ShaderMaterial get lights and shadow sampling (opt-in), or is the screen-space approximation the intended behavior for custom shaders?
- `2026-11-07T16:59:55Z`: Question 1 (decision): Should ShaderMaterial get opt-in lights and in-shader shadow sampling (like Blinn-Phong and PBR), or is the screen-space shadow mask the intended behavior for custom shaders?
- `2026-11-07T23:24:45Z`: Answer 1: we need to be consistent
- `2026-11-11T16:10:53Z`: Per answer 'we need to be consistent': ShaderMaterial gets opt-in samplesShadows. The renderer then binds lighting, lights, shadowMap and shadowSampler; ShaderMaterial.h adds ShaderMaterialLight/ShaderMaterialLighting and shaderMaterialShadow/shaderMaterialIncomingLight helpers; ShaderMaterial.lit(color:) is a sample. Opted-in materials skip the screen-space mask.

---

## 301: glTF animation channels with unsupported pointers are skipped

+++
status: closed
priority: low
kind: enhancement
labels: area:assets, area:animation, effort:s
created: 2026-11-07T15:41:13Z
updated: 2026-11-07T16:17:30Z
closed: 2026-11-07T16:17:30Z
+++

GLTFSceneGraph skips KHR_animation_pointer channels whose pointer it does not support, such as camera xmag and aspectRatio, and reports '<n> animation channels skipped' in warnings. Listed under Limitations in the README.

- `2026-11-07T16:17:31Z`: Closed as by design, with a better warning. Every KHR_animation_pointer target the scene graph can represent is mapped: node TRS/weights/visibility, all KHR_lights_punctual properties, camera yfov/ymag/znear/zfar, and every animatable material factor and texture transform (MetalSprocketsGLTF). The only pointers that cannot map are camera orthographic/xmag and perspective/aspectRatio: a camera's aspect ratio follows the view, as in SceneKit, so there is nothing to animate. The warning now names the skipped pointers (up to five, then a count) instead of only counting them. Test gltfSkippedPointerIsNamedInTheWarning failed before (count only), passes now.

---

## 302: Model I/O loading skips skins and blend shapes

+++
status: closed
priority: low
kind: enhancement
labels: area:assets, effort:l
created: 2026-11-07T15:41:13Z
updated: 2026-11-08T02:33:45Z
closed: 2026-11-08T02:33:45Z
+++

ModelIOSceneGraph does not import skins or blend shapes, and imports only perspective MDLCameras (orthographic cameras are skipped). glTF loading supports all three. Listed under Limitations in the README.

- `2026-11-07T16:25:15Z`: Orthographic cameras fixed: MDLCamera with .orthographic projection becomes an OrthographicProjection with halfHeight = sensorVerticalAperture / 20 (Model I/O passes USD's verticalAperture through, which USD measures in tenths of a scene unit for orthographic cameras; checked with a USDA file). Test orthographicCameraLoads failed before (camera skipped), passes now. Title narrowed to skins and blend shapes, still open: they need MDLSkeleton/MDLAnimationBindComponent and blend-shape support plus test assets.
- `2026-11-08T02:33:45Z`: Fixed skins: ModelIOSceneGraph now makes joint nodes under each MDLSkeleton's node (rest transforms), reads joint indices and weights (after addNormals, which can split vertices; largest 4 influences, normalized), sets a Skin with inverse bind matrices inverse(bindTransform) * geometryBindTransform, and samples MDLPackedJointAnimation into TRS channels. Tests skinLoadsAndDeformsTheMesh and jointAnimationBecomesChannels failed before (no skin, no animation) and pass now. Blend shapes cannot be done: Model I/O has no blend-shape API (checked the SDK headers), so USD blend shapes need a different loader (see #31).

---

## 303: Hit testing, bounds and PBR conversion need vertex buffers in shared storage

+++
status: closed
priority: low
kind: enhancement
labels: area:scenegraph, effort:m
created: 2026-11-07T15:41:13Z
updated: 2026-11-07T16:22:10Z
closed: 2026-11-07T16:22:10Z
+++

Positions for hit tests, bounds and PBR model conversion are read from mesh vertex buffers on the CPU. Meshes whose vertex buffers use private storage cannot be hit-tested, have no bounds, and cannot be converted. Listed under Limitations in the README.

- `2026-11-07T16:22:10Z`: Fixed: new MTLBuffer.cpuReadable and MetalMesh.cpuReadable() copy private-storage vertex and index buffers into shared buffers with a GPU blit, cached per buffer for as long as the original lives. Bounds, hit testing (positions, texcoords, indices), CPU deformation, flattening, subdivision and PBR conversion read through them. Note: on Apple silicon (unified memory) contents() on a private buffer happened to return readable memory, so the new test PrivateStorageTests passed before the fix too; the change follows Metal's contract (no CPU access to private storage), which matters on discrete GPUs. The test stays as a regression check.

---

## 304: Keynote has no level of detail slide

+++
status: closed
priority: low
kind: feature
labels: area:demo, effort:s
created: 2026-11-07T15:44:43Z
updated: 2026-11-07T16:29:59Z
closed: 2026-11-07T16:29:59Z
+++

Levels of detail (Node.levelsOfDetail, like SCNLevelOfDetail) are not shown anywhere in the Keynote demo. Nothing on a slide shows a node switching meshes as its distance from the camera changes.

- `2026-11-07T16:29:59Z`: Fixed: new 'Level of Detail' slide after Deformation. Three faceted icospheres (flat normals, so the triangle count is visible) slide back and forth in depth, out of phase, 11-27 units from the camera; each switches from a subdivision-3 icosphere to subdivision 1 at 15 units and subdivision 0 at 22. The code panel shows node.levelsOfDetail. Verified with offscreen renders (slide 19, frames 20 and 120); 15 demo tests pass (golden images are looked up by title, so the inserted slide does not shift them).

---

## 305: Keynote has no debug views slide

+++
status: closed
priority: low
kind: feature
labels: area:demo, effort:m
created: 2026-11-07T15:44:43Z
updated: 2026-11-07T16:41:44Z
closed: 2026-11-07T16:41:44Z
+++

The debug views (SceneGraphDebugMode: shaded, normals, texture coordinates, UV checker, world position, wireframe) and material channels (SceneGraphMaterialChannel) are not shown in the Keynote demo. The demo framework (SceneDemo) has no way to set a debug mode or material channel on the view for one slide.

- `2026-11-07T16:41:45Z`: Fixed: DemoScene has a debugMode, passed to SceneView and to the offscreen renderers (DemoSnapshot). New 'Debug Views' slide after Post-Processing: a sphere, torus, box and a D20 cycle through materials, normals, texture coordinates, UV checker, world position and wireframe, 2 s each, with a label naming the mode; leaving the slide clears it. A debug view replaces every material in the view, so the title and code panel change too; the panel is readable in the Materials phase. Verified with renders of all six phases; 15 demo tests pass. Material channels are not shown (the PBR renderer does not support them yet).

---

## 306: Keynote has no transform gizmo or selection outline slide

+++
status: closed
priority: low
kind: feature
labels: area:demo, effort:m
created: 2026-11-07T15:44:43Z
updated: 2026-11-07T16:47:56Z
closed: 2026-11-07T16:47:56Z
+++

SceneSprocketsGizmos (TransformGizmo, SelectionOutline) is not shown in the Keynote demo. The Keynote's SceneView has no manipulator or overlay, so a slide cannot show the gizmo's handles or an outline around a selected node.

- `2026-11-07T16:47:56Z`: Fixed: new 'Gizmos' slide after Hit Testing selects a box, outlines it (SelectionOutline) and cycles the TransformGizmo through translate, rotate and scale (2.5 s each). Support: DemoScene.showsSelectionOutline and gizmoMode; SceneDemoView passes the outline as SceneView's overlay and follows gizmoMode; DemoSnapshot draws the outline and gizmo after the scene when a node is selected, like SceneView, so CLI renders and videos show them. ManipulatorOverlayPass is now public (with docs) so code outside SceneView can draw a manipulator overlay. Verified with renders of all three modes; 15 demo tests and 333 package tests pass.

---

## 307: Keynote has no slide for the SwiftECS world

+++
status: closed
priority: low
kind: feature
labels: area:demo, effort:m
created: 2026-11-07T15:45:06Z
updated: 2026-11-07T16:53:11Z
closed: 2026-11-07T16:53:11Z
+++

The Keynote demo does not show that node data lives in a SwiftECS World (SceneGraph.world, #250), or that an ECS app can query and write node components directly.

## Proposed slide (per schwa)
3D boids: a flock of nodes moved by a SwiftECS system that reads and writes NodeTransformComponent through sceneGraph.world. SwiftECS has a 2D Boids demo with a parallel flocking system to draw from.

- `2026-11-07T16:53:11Z`: Fixed: new 'SwiftECS World' slide before SceneView. 120 cone boids are scene graph nodes; the demo adds a BoidVelocity component to their entities through sceneGraph.world, and each frame a SwiftECS System (query Write<NodeTransformComponent>, Write<BoidVelocity>) applies cohesion, alignment, separation and a bounding box, and writes the node transforms directly in the World, which moves the nodes. Neighbors come from a world.query snapshot taken before the system runs (callbacks cannot read the World). The demo package now depends on SwiftECS directly. Verified with renders at frames 30, 240 and 480 (the flock forms and stays below the title); 15 demo tests pass.

---

## 308: Keynote slide transitions change lighting or depth partway through

+++
status: closed
priority: medium
kind: bug
labels: area:demo, area:renderer, effort:m
created: 2026-11-07T17:07:45Z
updated: 2026-11-07T17:55:56Z
closed: 2026-11-07T17:55:56Z
+++

During transitions between keynote slides, objects change how they look partway through the transition, as if their lighting, depth or clipping changes.

Example: going from the Lights slide to the Actions slide, the lit spheres on the Lights slide lose their bottom half when the transition starts.

Most transitions show some problem like this, not only Lights to Actions.

Steps to reproduce:
1. Open the Introduction to SceneSprockets demo (keynote).
2. Go to the Lights slide.
3. Advance to the Actions slide and watch the spheres on the Lights slide.

Expected: the outgoing slide fades out unchanged while the camera moves.
Actual: parts of the outgoing slide's objects change or disappear (for example, the bottom half of the lit spheres) as the transition starts.

---

## 309: Keynote settings have no way to jump to a slide

+++
status: closed
priority: low
kind: feature
labels: area:demo, effort:s
created: 2026-11-07T17:07:55Z
updated: 2026-11-07T17:55:56Z
closed: 2026-11-07T17:55:56Z
+++

The keynote demo's settings (inspector) have Auto-advance and Seconds per Slide, but no way to go to a particular slide. Reaching a slide late in the deck means stepping through every slide before it.

## Proposed fix (per schwa)
Add a "go to slide" picker to the keynote's settings.

---

## 310: Keynote slide order does not follow a clear progression

+++
status: closed
priority: low
kind: task
labels: area:demo, effort:s
created: 2026-11-07T17:07:56Z
updated: 2026-11-07T17:55:56Z
closed: 2026-11-07T17:55:56Z
+++

The keynote's slides are in the order they were added, not an order that tells a story. For example, SceneView (the usual entry point) comes near the end, related slides are spread apart, and specialist or debugging features sit between basic ones.

## Proposed order rules (per schwa)
- SceneView near the start.
- The more esoteric, debug-oriented or nerdy a slide, the later in the deck.
- Animation slides close together.
- Particle slides close together.
- UI, picking and debug slides at the end.

---

## 311: Keynote title slide has no playful exit into the deck

+++
status: closed
priority: low
kind: feature
labels: area:demo, effort:m
created: 2026-11-07T17:08:06Z
updated: 2026-11-07T18:44:16Z
closed: 2026-11-07T18:44:16Z
+++

The keynote's first slide shows flat (2D) title text. Moving to the next slide only extrudes and turns the titles before the camera flies away, which does not show off the library much.

## Proposed behavior (per schwa)
- When the user moves to the next slide, convert the 2D title text into 3D blocks (for example, one per letter).
- Give the blocks physics so they fall and tumble out of frame.
- Then cross-fade, or cut straight, to slide 2.

Related: the current extrude-and-turn transition from the title slide (uncommitted at the time of filing).

---

## 312: SceneView camera control is not configurable like SceneKit's

+++
status: closed
priority: medium
kind: feature
labels: area:ui, effort:m
created: 2026-11-07T17:16:02Z
updated: 2026-11-07T19:00:23Z
closed: 2026-11-07T19:00:23Z
+++

SceneView has one built-in camera control (options: .allowsCameraControl) with no way to configure it. SceneKit's SCNView exposes defaultCameraController (SCNCameraController) with interaction modes (orbitTurntable, orbitArcball, fly, pan, truck), inertia, a target point, and limits such as maximum and minimum vertical angle, which apps tune with a few properties.

There is no equivalent here: an app cannot pick a mode, turn inertia on or off, set orbit limits, or read and drive the controller from code without building its own camera control (Interaction3D) around SceneView's cameraMatrix binding.

- `2026-11-07T17:56:37Z`: Related: #106 (make the API more SceneKit-like) and #313 (keyboard/game controller navigation).
- `2026-11-07T19:00:23Z`: Done: SceneCameraControl (via .sceneCameraControl(_:)) sets turntable or arcball mode, rotate/zoom/pan speeds, and distance and pitch limits; the orbit target was already SceneView's cameraTarget. Not done: inertia, and fly/pan-only modes. Interaction3D has no inertia or fly mode, and adding them belongs in that package. Limits are applied by clamping the camera after each change, so they hold for both modes. Unit-tested; not tried by hand in an app.

---

## 313: No keyboard (WASD) or game controller camera navigation

+++
status: closed
priority: medium
kind: feature
labels: area:ui, effort:s
created: 2026-11-07T17:16:02Z
updated: 2026-11-12T19:33:49Z
closed: 2026-11-12T19:33:49Z
+++

SceneView offers no keyboard or game controller navigation. There is no built-in way to fly or walk the camera with WASD (and arrow keys or mouse look), or with a game controller's sticks and triggers (GameController framework). Apps and demos that want first-person or fly-through navigation must handle key events and GCController input themselves and drive the cameraMatrix binding.

Related: Documentation/Features.md lists 'Camera controllers: first person, fly, follow' and 'Game controller and keyboard input mapping' as not done.

- `2026-11-07T17:56:37Z`: Related: #312 (configurable camera control; WASD/controller could be one of its modes).
- `2026-11-08T01:33:09Z`: Unblocked: Interaction3D fixed the FPV gaps that made us drop our own FlyNavigation (Interaction3D #39 start from bound camera pose and follow external changes, #40 cross-platform and opt-in toolbar, #41 WASD gated on view focus, #42 Q/E altitude, arrow-key look, Shift fast-move). Fixes are on Interaction3D main after 0.1.16 and are not yet in a tagged release. SceneSprockets still pins upToNextMinor 0.1.16.
- `2026-11-08T02:26:12Z`: Autonomous run: blocked on a release. Interaction3D main (cc8f4e5c) is pushed with the FPV fixes (#39-#42), but the newest tag is still 0.1.16. SceneSprockets pins upToNextMinor(from: 0.1.16) in Package.swift and the Demo and Composer packages; pinning a branch or revision in a library manifest is not acceptable, and I may not create or push tags. Unblocker: tag Interaction3D 0.1.17 (and push it); then this can use FPVMovementModifier behind SceneCameraControl.
- `2026-11-12T04:35:51Z`: Unblocked: Interaction3D 0.2.1 (already the pinned version) has WASD (WASDController), game controller (GameControllerMovementController), FPV fly (FPVNavigator, .fpvMovement(_:)) with speed/fast/mouse/turn settings and free flight, plus flight-sim and RTS modes. What is missing is in SceneSprockets: CameraControl.InteractionMode has only turntable and arcball, so SceneView offers no way to use these. Also covers the fly-mode part of #348.
- `2026-11-12T19:33:50Z`: Added CameraControl.Mode.fly (Interaction3D fpvMovement: WASD/arrows/Q-E/Shift, drag look, game controller) with flySpeed; rotationSpeed scales turn rates.

---

## 314: No SceneSprocketsAddOns target for optional, larger features

+++
status: closed
priority: low
kind: task
labels: area:addons, effort:s
created: 2026-11-07T17:16:52Z
updated: 2026-11-08T02:37:57Z
closed: 2026-11-08T02:37:57Z
+++

SceneSprockets has no product for optional features that build on the scene graph but do not belong in the core library or a material renderer (for example terrain, voxels or other content generators). Such features would currently have to go into SceneSprockets itself, which every app links, or live in the demos where apps cannot use them.

## Proposed fix (per schwa)
Add a new target and product, SceneSprocketsAddOns.

- `2026-11-08T02:37:56Z`: Added the SceneSprocketsAddOns product and target (depends on SceneSprockets, SceneSprocketsBlinnPhong, SwiftMesh) with a test target and DocC catalog; listed in README, CHANGELOG and just check-docs. Landed in the same commit as #320 (ProceduralTree), because a SwiftPM target needs at least one source file.

---

## 315: No terrain, heightmap or voxel content in SceneSprockets

+++
status: closed
priority: low
kind: feature
labels: area:addons, effort:xl, has-subtasks
depends: 314, 351, 352
created: 2026-11-07T17:16:53Z
updated: 2026-11-08T03:36:47Z
closed: 2026-11-08T03:36:47Z
+++

SceneSprockets has no way to build landscapes: no terrain or heightmap meshes (with level of detail for large areas), and no voxel worlds (a 'Minecraft lite': chunked block grids with meshing, editing and texturing). Documentation/Features.md lists 'Terrain / heightmaps' as not done.

## Proposed scope (per schwa)
Add these, and similar content, to the SceneSprocketsAddOns target (#314): landscape/terrain rendering, voxels, etc.

- `2026-11-07T17:19:23Z`: Starting points in MetalSprocketsExamples: the Voxel example (compute-raymarched voxel volumes) and its MagicaVoxel .vox loader, MetalSprocketsExamples/Packages/MetalSprocketsExamples/Sources/MetalSprocketsExamples/Demos/VoxelDemo/.
- `2026-11-08T03:35:04Z`: Split (per schwa) into #351 (heightmap terrain) and #352 (voxel worlds). This issue now tracks both.
- `2026-11-08T03:36:47Z`: Closed (per schwa). Remaining work tracked in #351 (heightmap terrain); voxels are #352 (deferred).
- `2026-11-12T04:33:29Z`: Moved to SceneSprocketsAddOns #2 (closed there too).

---

## 316: No signed distance field (SDF) blobs

+++
status: closed
priority: low
kind: feature
labels: area:addons, effort:l, deferred
created: 2026-11-07T17:17:05Z
updated: 2026-11-12T04:33:30Z
closed: 2026-11-12T04:33:30Z
+++

SceneSprockets cannot show signed distance field shapes, such as metaballs or blobs that merge smoothly when they move close together. There is no way to describe a shape as a distance function (spheres, capsules and boxes combined with smooth union, subtraction or intersection) and draw it in a scene with the other nodes, lit and depth-tested like meshes.

Related: SceneSprocketsAddOns target (#314).

\- `2026-11-07T17:19:23Z`: Starting points in MetalSprocketsExamples: the SDF example (3D SDF raymarching), MetalSprocketsExamples/Packages/MetalSprocketsExamples/Sources/MetalSprocketsExamples/Demos/SDFDemo/, and Tiled SDF (tile-culled 2D SDF), MetalSprocketsExamples/Packages/MetalSprocketsExamples/Sources/MetalSprocketsExamples/Demos/TiledSDFDemo/.
\- `2026-11-08T02:45:53Z`: Added SignedDistanceShape to SceneSprocketsAddOns: sphere, rounded box and capsule primitives with smooth union, subtraction and intersection; distance(at:), normal(at:), bounds, surface(cellSize:) and makeMesh(device:cellSize:). The shape is meshed on the CPU with marching tetrahedra (no case tables) and gradient normals, so it is an ordinary mesh: lit, depth-tested and shadowed with any material, no new renderer. Tests: primitive distances, smooth union merges nearby spheres, subtraction/intersection, a meshed sphere lies on the sphere with outward winding and normals, and empty shapes make no mesh. Not done: GPU raymarching (the MetalSprocketsExamples approach); rebuild the mesh when the shape moves.
\- `2026-11-08T03:34:47Z`: Reopened. The CPU-meshed SignedDistanceShape (marching tetrahedra) was removed: meshing took 23-243 ms in Release and seconds in Debug for a few blobs (#349), too slow for shapes that move.

## Proposed fix (per schwa)
Render SDFs the normal way (raymarching on the GPU) and tie them into the existing material shaders (Blinn-Phong, PBR), so SDF shapes are lit, shadowed and depth-tested like meshes.

- `2026-11-12T04:33:30Z`: Moved to SceneSprocketsAddOns #3.
- `2026-11-12T04:33:30Z`: Moved to SceneSprocketsAddOns #3.

---

## 317: Keynote Thank You slide is a plain title

+++
status: closed
priority: low
kind: feature
labels: area:demo, effort:m
created: 2026-11-07T17:18:35Z
updated: 2026-11-07T18:39:22Z
closed: 2026-11-07T18:39:22Z
+++

The keynote's last slide only shows "Thank You" with one light. It ends the deck quietly instead of showing off what the library can do.

## Proposed behavior (per schwa)
Show "Thank You" on its own for about 0.5 seconds, then go wild: particles, moving lights, glass and other effects together.

---

## 318: No ocean or water surface, or procedural sky

+++
status: closed
priority: low
kind: feature
labels: area:addons, effort:l, deferred
depends: 314
created: 2026-11-07T17:19:21Z
updated: 2026-11-12T04:33:31Z
closed: 2026-11-12T04:33:31Z
+++

SceneSprockets has no ocean or water surface node, and no procedural sky. Documentation/Features.md lists 'Water and ocean surfaces' and 'Skybox / procedural sky' (the sky gradient exists, but no physical sky) as missing.

Starting point: the Open Sea example in MetalSprocketsExamples (Gerstner-wave ocean with an analytic sky), MetalSprocketsExamples/Packages/MetalSprocketsExamples/Sources/MetalSprocketsExamples/Demos/OpenSeaDemo/. Candidate for SceneSprocketsAddOns (#314).

- `2026-11-08T02:46:09Z`: Autonomous run: scoped, not changed. Two parts with design choices: (1) Ocean: the Open Sea example is a Gerstner-wave vertex shader with its own sun and analytic sky reflection (375 lines of Metal). As a ShaderMaterial in SceneSprocketsAddOns it would not see the scene's lights or shadows (ShaderMaterial gets none), only a sun direction parameter, and needs the app to pass time each frame; the alternative is CPU Gerstner displacement of a mesh drawn with PBR (lit, but CPU cost per frame). Same lit-vs-self-contained question as #322 and #300. (2) Procedural sky: needs a new Environment.Background case in the core (it is Codable and archived), plus a sun direction that could also drive a directional light. Question: for the ocean, unlit ShaderMaterial with its own sun, or CPU-displaced PBR mesh? For the sky, OK to add a Background case such as .physicalSky(sunDirection:turbidity:) to the core?
- `2026-11-12T04:33:30Z`: Moved to SceneSprocketsAddOns #4.
- `2026-11-12T04:33:31Z`: Moved to SceneSprocketsAddOns #4.

---

## 319: No grass or foliage fields

+++
status: closed
priority: low
kind: feature
labels: area:addons, effort:l, deferred
depends: 314
created: 2026-11-07T17:19:21Z
updated: 2026-11-12T04:32:25Z
closed: 2026-11-12T04:32:25Z
+++

SceneSprockets cannot cover ground with grass or similar foliage: there is no node that scatters many blades or plants over a surface cheaply, with wind. Documentation/Features.md lists 'Foliage with wind' as missing.

Starting points in MetalSprocketsExamples: Grass (mesh-shader procedural grass), MetalSprocketsExamples/Packages/MetalSprocketsExamples/Sources/MetalSprocketsExamples/Demos/GrassDemo/, and Meadow (ray-traced procedural meadow), MetalSprocketsExamples/Packages/MetalSprocketsExamples/Sources/MetalSprocketsExamples/Demos/MeadowDemo/. Candidate for SceneSprocketsAddOns (#314); pairs with terrain (#315).

- `2026-11-08T02:46:17Z`: Autonomous run: scoped, not changed. 'Cheap, many blades, with wind' needs per-frame GPU vertex animation (the Grass example uses a mesh shader). In SceneSprockets that is either a ShaderMaterial in SceneSprocketsAddOns (no scene lights or shadows, own sun parameter) or wind support in the Blinn-Phong/PBR vertex shaders (lit, but touches every renderer). Static scattered blades on the CPU would be lit but have no wind and cost a lot of vertices. Punting: same lit-vs-self-contained decision as #318, #322 and #300. Question: which approach, and should it wait for terrain (#315) to scatter on?
- `2026-11-12T04:32:26Z`: Closed in deferred-issue cleanup: wishful, with no concrete use case in SceneSprockets.
- `2026-11-12T04:33:31Z`: Moved to SceneSprocketsAddOns #5 (closed there too).

---

## 320: No reusable procedural tree generator

+++
status: closed
priority: low
kind: feature
labels: area:addons, effort:m
depends: 314
created: 2026-11-07T17:19:21Z
updated: 2026-11-08T02:37:57Z
closed: 2026-11-08T02:37:57Z
+++

SceneSprockets has no reusable way to generate trees. The demos' Tree Appreciator grows trees, but that code lives in the demo package, where apps cannot use it.

Starting points: the Tree Generator example in MetalSprocketsExamples (space-colonization trees), MetalSprocketsExamples/Packages/MetalSprocketsExamples/Sources/MetalSprocketsExamples/Demos/TreeGeneratorDemo/, and the demos' Demo/Packages/SceneSprocketsDemos/Sources/SceneSprocketsDemos/TreeAppreciator/. Candidate for SceneSprocketsAddOns (#314).

- `2026-11-08T02:37:56Z`: Added ProceduralTree to SceneSprocketsAddOns: Parameters (with random(seed:)), deterministic growth from a seed, public branches and leaves for custom geometry, and makeNode(device:) for a flat-shaded Blinn-Phong mesh. The algorithm is the demo's (TreeAppreciator) without its game-only parts (differences, fruit, blossoms, birds); the demo still uses its own copy because its growth is interleaved with those differences. 5 tests in SceneSprocketsAddOnsTests (determinism, shape, branch limit, bare tree, node submeshes).
- `2026-11-08T03:30:21Z`: Removed ProceduralTree from SceneSprocketsAddOns (per schwa: the tree can die). Not doing a reusable tree generator; the demo's Tree Appreciator keeps its own code. Closed as won't do.
- `2026-11-12T04:33:32Z`: Moved to SceneSprocketsAddOns #6 (closed there too).

---

## 321: No point cloud node

+++
status: closed
priority: low
kind: feature
labels: area:addons, effort:m
depends: 314
created: 2026-11-07T17:19:22Z
updated: 2026-11-08T02:42:24Z
closed: 2026-11-08T02:42:24Z
+++

SceneSprockets has no node for point clouds (for example scanned data or PLY points) drawn as sized, colored points. Documentation/Features.md marks point clouds as possible with ShaderMaterial but needing an example.

Starting point: the Point Cloud example in MetalSprocketsExamples, MetalSprocketsExamples/Packages/MetalSprocketsExamples/Sources/MetalSprocketsExamples/Demos/PointCloudDemo/. Candidate for SceneSprocketsAddOns (#314).

- `2026-11-08T02:42:24Z`: Added PointCloud to SceneSprocketsAddOns: points with position and color, a pointSize in screen points, makeMaterial() (a ShaderMaterial with new PointCloud.metal shaders in SceneSprocketsShaders: round points via point_coord, node opacity applied) and makeNode(device:) (a .point-primitive mesh that casts no shadow). Tests: an 8-point dot renders round, centered and red (52 pixels, square would be 64); empty clouds make empty nodes; translucent colors make a transparent material. Note: the first version put pointSize at [[buffer(0)]], which collides with the mesh's vertex buffer and drew nothing; ShaderMaterial parameters in vertex functions must use slots above the vertex buffers.
- `2026-11-12T04:33:32Z`: Moved to SceneSprocketsAddOns #7 (closed there too).

---

## 322: No dissolve effect for nodes

+++
status: closed
priority: low
kind: feature
labels: area:addons, effort:m, deferred
depends: 314
created: 2026-11-07T17:19:22Z
updated: 2026-11-12T04:33:32Z
closed: 2026-11-12T04:33:32Z
+++

SceneSprockets has no way to dissolve a node in or out (for example for teleport, spawn or destroy effects); only opacity fades exist.

Starting point: the Mesh Dissolve example in MetalSprocketsExamples (triplanar-grid dissolve effects), MetalSprocketsExamples/Packages/MetalSprocketsExamples/Sources/MetalSprocketsExamples/Demos/MeshDissolveDemo/. Candidate for SceneSprocketsAddOns (#314).

- `2026-11-08T02:42:41Z`: Autonomous run: scoped, not changed. The MetalSprocketsExamples dissolve discards fragments by a 3D noise field and draws an edge glow, in its own shader. In SceneSprockets that can be done two ways: (a) a ShaderMaterial in SceneSprocketsAddOns that replaces the node's material while it dissolves (self-contained, but unlit: ShaderMaterial gets no lights, so a Blinn-Phong or PBR node changes look when the dissolve starts); or (b) a node-level dissolve amount (like opacity) that Blinn-Phong, PBR (MetalSprocketsPBR) and ShaderMaterial shaders all honor (looks right, but touches every material renderer and the PBR package). Punting: this is a design choice. Question: (a) add-on material, or (b) node-level dissolve in every renderer?
- `2026-11-12T04:33:32Z`: Moved to SceneSprocketsAddOns #8.
- `2026-11-12T04:33:33Z`: Moved to SceneSprocketsAddOns #8.

---

## 323: No volumetric clouds

+++
status: closed
priority: low
kind: feature
labels: area:addons, effort:l, deferred
depends: 314
created: 2026-11-07T17:19:22Z
updated: 2026-11-12T04:31:39Z
closed: 2026-11-12T04:31:39Z
+++

SceneSprockets cannot show volumetric clouds in a scene's sky. Documentation/Features.md lists 'Volumetric lighting and fog' as missing.

Starting point: the cloud demo in MetalSprocketsExamples (sun-lit volumetric cloud with progressive accumulation), MetalSprocketsExamples/Packages/MetalSprocketsExamples/Sources/MetalSprocketsExamples/Demos/CloudDemo/CloudDemoView.swift. It is not in the examples README and still has temporary #242 bisect code. Candidate for SceneSprocketsAddOns (#314).

- `2026-11-08T02:46:26Z`: Autonomous run: scoped, not changed. Volumetric clouds are a raymarched full-screen pass that needs the scene depth (to stop at geometry), a sun direction and a sky to sit in. That means a new pass in SceneGraphRenderer's post-pass chain (like FogPass) or an Environment.Background option, not a self-contained add-on node; the CloudDemo source also relies on progressive accumulation over frames, which does not fit a moving camera. Punting: depends on the procedural sky decision in #318 and on where sky effects live. Question: should clouds be part of the sky/background (#318) or a post pass like fog?
- `2026-11-12T04:31:39Z`: Closed in deferred-issue cleanup: wishful: volumetric clouds, with no concrete use case in SceneSprockets.
- `2026-11-12T04:33:33Z`: Moved to SceneSprocketsAddOns #9 (closed there too).

---

## 324: No fluid simulation

+++
status: closed
priority: low
kind: feature
labels: area:addons, effort:xl, deferred
depends: 314
created: 2026-11-07T17:19:23Z
updated: 2026-11-12T04:31:39Z
closed: 2026-11-12T04:31:39Z
+++

SceneSprockets has no fluid simulation, such as a water volume that splashes and flows around objects.

Starting point: the FLIP Fluid example in MetalSprocketsExamples (3D PIC/FLIP simulation), MetalSprocketsExamples/Packages/MetalSprocketsExamples/Sources/MetalSprocketsExamples/Demos/MetalFLIPDemo/. A later candidate for SceneSprocketsAddOns (#314): heavier than the others.

- `2026-11-12T04:31:39Z`: Closed in deferred-issue cleanup: wishful: FLIP fluid simulation, xl effort, with no concrete use case in SceneSprockets.
- `2026-11-12T04:33:33Z`: Moved to SceneSprocketsAddOns #10 (closed there too).

---

## 325: Depth direction (reverse-Z or normal Z) cannot be switched at run time

+++
status: open
priority: low
kind: feature
labels: area:renderer, effort:m
milestone: Rendering
created: 2026-11-07T17:54:10Z
updated: 2026-11-20T06:32:25Z
+++

The renderer always uses reverse-Z (projection multiplied by .reverseZ, with a matching depth compare and clear value). There is no way to switch a view between reverse-Z and normal Z, and no automatic choice. Code that reads or writes depth (shadow maps, hit testing, depth debug views, post-processing, custom shader materials, gizmos, the sky background) assumes one convention, so changing it in one place gives wrong results somewhere else.

## Proposed behavior (per schwa)
The depth mode is user-controlled through an API, with no side effects: everything that uses depth keeps working in both modes. Changing MetalSprocketsPBR, MetalSprocketsAddOns and MetalSprocketsParticles in step is fine.

The reverse-Z assumption is in about 45 files here (SceneSprockets, MetalSprocketsPBR) and 24 in MetalSprocketsAddOns and MetalSprocketsParticles, which this repo uses as released packages. Doing only the in-repo part would break gizmos and particles in normal-Z views. Upstream work: MetalSprocketsAddOns#137, MetalSprocketsParticles#246.

Decided (2026-11-23): land and release the two packages first, then do SceneSprockets and MetalSprocketsPBR in one change that bumps them? Decision: yes.

---

## 326: Keynote transition between Lights and Shadows slides still looks wrong

+++
status: closed
priority: medium
kind: bug
labels: area:demo, effort:s
created: 2026-11-07T17:55:56Z
updated: 2026-11-07T18:14:14Z
closed: 2026-11-07T18:14:14Z
+++

Moving between the Lights and Shadows slides in the keynote demo still shows a visible jump, even after the per-slide light fix (#308).

Steps to reproduce:
1. Open the Introduction to SceneSprockets demo (keynote).
2. Go to the Lights slide.
3. Advance to Shadows, and back.

Expected: a smooth crossfade and camera fly, like other transitions.
Actual: the look changes abruptly partway through. Unverified guesses: shadows switch on about 0.8 s in while Shadows is already half faded in; the slides' lighting differs a lot (dim colored point lights against a bright sun); the camera angle for Shadows differs from every other slide.

- `2026-11-07T18:11:17Z`: #334 (fixed camera height on every slide; the Shadows slide now tilts its models) and #333 (fog eases in) remove two of the suspected causes. Shadows still switch on about 0.8 s into the transition.

---

## 327: Keynote Glass slide looks wrong while transitioning in and out

+++
status: closed
priority: medium
kind: bug
labels: area:demo, effort:s
milestone: Correctness
created: 2026-11-07T17:55:57Z
updated: 2026-11-20T06:32:00Z
closed: 2026-11-16T21:40:40Z
+++

The Glass slide in the keynote demo does odd things while it fades in and while it fades out. Cause not investigated.

Steps to reproduce:
1. Open the Introduction to SceneSprockets demo (keynote).
2. Go to the slide before Glass (Blend Modes) and advance to Glass, then advance to PBR Extensions.

Expected: the glass objects fade in and out smoothly with the rest of the slide.
Actual: the glass objects look wrong during both transitions.

\- `2026-11-07T18:17:59Z`: Investigated with renders of Blend Modes -> Glass -> PBR Extensions (auto-advance, 2 s per slide). Observed: (1) the checkered wall and colored bars look about as bright mid-fade as when fully faded in, while the title and code panel fade normally; (2) the three glass objects are missing for most of the fade-in and fade-out. Ruled out: instanced drawing of the tiles (one mesh per tile looks the same) and the PBR transmission pre-pass (transmissionFactor 0 looks the same). Blinn-Phong outputs straight alpha with emission included, and faded entries are classified as transparent, so neither explains it. Punting: root cause still unclear. Unblocker: a GPU capture of one mid-fade frame (Glass at about 40% opacity) to see which pass draws the wall and with what blend state, or confirmation that what you see matches (1) and (2).
\- `2026-11-08T02:25:28Z`: Root cause found (renders of the Glass slide with the slide node at opacity 0.5, using scenesprockets-demos --render and a temporary debug hook, now reverted):
1. Wall and bars too bright mid-fade: Blinn-Phong materials default to cullMode .none, and transparent entries draw back faces then front faces (#120). A faded closed box therefore blends twice: 0.5 + 0.5 x 0.5 = 75% coverage. Measured: a light wall tile is sRGB 172 at opacity 0.5 vs 184 at 1; one blended layer would be about 145. The same applies to every faded closed Blinn-Phong mesh, not only this slide.
2. Glass missing mid-fade: the PBR transmission backdrop is built by makeOpaqueContent (SceneGraphRenderer.swift:286), which keeps only !isTransparent entries. Once the slide fades, the wall and bars become transparent, so the backdrop is empty and the faded glass refracts black; only its highlights remain.
Punting: both fixes change renderer behavior for every fade, so they need a decision. Question: for node-opacity fades, should a mesh fade as one surface (depth prepass for faded entries, so only the nearest face blends), or should faded entries just cull back faces (cheap, but double-sided planes seen from behind vanish while fading)? And should the transmission backdrop include transparent and faded entries of other renderers?

- `2026-11-11T15:58:52Z`: Question 1 (decision): Node-opacity fades of closed meshes blend twice (back + front faces). Fix with a depth prepass for faded entries (correct, costs a pass) or cull back faces while fading (cheap; double-sided planes seen from behind vanish mid-fade)?
- `2026-11-11T15:58:52Z`: Question 2 (decision): Should the PBR transmission backdrop (makeOpaqueContent) include transparent/faded entries of other renderers, so faded glass still refracts the faded scene behind it?
- `2026-11-11T15:58:53Z`: Auto-fixer run: root cause already known (see 2026-11-08 comment). Punting again: both fixes change renderer behavior for every fade. Unblocker: answer 327-Q1 and 327-Q2.
- `2026-11-16T21:26:22Z`: Answer 1: Best is bette rthan cheap
- `2026-11-16T21:26:29Z`: Answer 2: Yes

---

## 328: Keynote slides show transform gizmos when objects are tapped

+++
status: closed
priority: medium
kind: bug
labels: area:demo, effort:s
created: 2026-11-07T17:56:13Z
updated: 2026-11-07T18:05:03Z
closed: 2026-11-07T18:05:03Z
+++

In the keynote demo, tapping an object on some slides (possibly all) selects it and shows a transform gizmo (widget). Only the Gizmos slide is meant to show selection and gizmos; on other slides tapping objects should not bring up editing widgets.

Steps to reproduce:
1. Open the Introduction to SceneSprockets demo (keynote).
2. Go to any slide other than Gizmos (for example Materials).
3. Click or tap an object.

Expected: no selection outline or gizmo appears (except on the Gizmos slide).
Actual: the object gets a gizmo.

---

## 329: Keynote Slide picker jumps animate across the deck and show nothing

+++
status: closed
priority: medium
kind: bug
labels: area:demo, effort:xs
created: 2026-11-07T17:57:16Z
updated: 2026-11-07T18:01:04Z
closed: 2026-11-07T18:01:04Z
+++

Choosing a slide from the keynote's Slide picker (#309) runs the normal transition from the current slide. For a far-away slide, the camera flies across the deck while every slide between them is hidden, so nothing shows until the new slide fades in.

Steps to reproduce:
1. Open the Introduction to SceneSprockets demo (keynote).
2. On slide 1, pick a far slide (for example Physics) from the Slide picker.

Expected: the picked slide appears.
Actual: an animated camera fly over an empty scene, then the slide fades in.

## Proposed behavior (per schwa)
Picker jumps switch instantly (a pop) to the new slide. Arrow keys, clicks and auto-advance keep the animated transition.

---

## 330: Twenty-sided die is missing many numerals in the debug view

+++
status: closed
priority: medium
kind: bug
labels: area:demo, effort:s
created: 2026-11-07T17:59:02Z
updated: 2026-11-08T03:49:13Z
closed: 2026-11-08T03:49:13Z
+++

In the keynote's debug view, the twenty-sided die (d20) shows numerals on only some of its faces; many faces have no numeral.

Steps to reproduce:
1. Open the Introduction to SceneSprockets demo (keynote).
2. Go to the Debug Views slide and watch the d20 as the debug modes change.

Expected: every face of the d20 shows its numeral.
Actual: many faces show no numeral.

Cause not investigated (for example whether the numerals are missing from the geometry or are hidden only by the debug view).

- `2026-11-07T18:21:07Z`: Investigated. The d20 numbers atlas has all 20 numerals (dumped DiceGeometry(.d20).mask), and the base color and normal map use the same vertical flip, so the data is not missing. In Materials mode (the only mode that shows the dice texture; the debug modes replace every material, so no numerals there is expected), numerals on faces turned toward the camera render black and clear (15, 16, 17), while faces seen at a steep angle show only faint silver outlines or almost nothing (9, 13, 14, 18, 20), independent of atlas row. My guess (unverified): at grazing angles, Fresnel and the 0.15 clearcoat reflect the environment over the near-black numbers, so they nearly match the ivory body. Punting: fixing this is a look decision. Unblocker: which do you prefer: (a) stronger number color/less clearcoat for Classic Ivory, (b) a different die style on this slide, or (c) is the numeral loss you see in the Dice demo too (then it is a dice-material issue, not a keynote one)?
- `2026-11-08T03:49:13Z`: Fixed. Not lighting: test renders of D4-D20 from 24 directions showed faces pointing straight at the camera with no numeral (and the D10 showing only 2, 4, 6, 8), while an unlit mask-only material showed every face numbered. Two bugs partly cancelled: DiceGeometry laid faces out with right = cross(normal, up), which points left seen from outside, so every numeral was mirrored; the style textures and the normal map were then loaded flippedVertically, which made the numerals readable again but moved every face to the wrong atlas row, so faces mapped onto the atlas's empty row were blank and the rest showed another face's number. Now right = cross(up, normal) and nothing is flipped; all faces of all dice show their own numeral. No automated test: the check was visual (render sheets); demo tests pass.

---

## 331: Keynote has no presenter notes window

+++
status: closed
priority: low
kind: feature
labels: area:demo, effort:m
created: 2026-11-07T18:00:59Z
updated: 2026-11-07T18:48:37Z
closed: 2026-11-07T18:48:37Z
+++

The keynote demo has no way to show presenter notes. When presenting, there is no separate window (for example on a second display) that shows notes for the current slide and follows the slide as it changes.

Expected: a presenter notes window that shows the current slide's notes and stays in step with the deck (arrow keys, clicks, auto-advance, Slide picker).

- `2026-11-07T18:48:37Z`: Done on macOS: Window > Presenter Notes (Option-Command-P) shows the current slide's title, number, notes and next slide, following arrow keys, clicks, auto-advance and the Slide picker. Not on iOS/visionOS. Not checked in the running app (only unit-tested and built); please open it once to confirm the layout.

---

## 332: Keynote slides have no presenter notes content

+++
status: closed
priority: low
kind: feature
labels: area:demo, effort:m
depends: 331
created: 2026-11-07T18:01:00Z
updated: 2026-11-07T18:52:26Z
closed: 2026-11-07T18:52:26Z
+++

None of the keynote's slides have presenter notes: there is no text describing what to say for each slide.

Expected: every slide has notes, shown in the presenter notes window (#331).

---

## 333: Keynote Fog slide: fog switches on abruptly at the end of the transition

+++
status: closed
priority: medium
kind: bug
labels: area:demo, effort:s
created: 2026-11-07T18:04:39Z
updated: 2026-11-07T18:07:40Z
closed: 2026-11-07T18:07:40Z
+++

Moving to the Fog slide in the keynote demo, the slide fades in without fog, then the fog switches on all at once near the end of the transition. The change is abrupt.

Steps to reproduce:
1. Open the Introduction to SceneSprockets demo (keynote).
2. Go to the slide before Fog (Shadows) and advance to Fog.

Expected: the fog is visible as the slide appears, or fades in smoothly.
Actual: no fog during most of the transition, then a sudden jump to full fog.

Related: #308. Scene-wide settings (fog, shadows, post-processing) now change once the outgoing slide has faded out, about 0.8 s into the transition; the same timing affects shadows in #326.

---

## 334: Keynote camera angle changes between slides instead of staying fixed

+++
status: closed
priority: medium
kind: bug
labels: area:demo, effort:s
created: 2026-11-07T18:04:45Z
updated: 2026-11-07T18:11:17Z
closed: 2026-11-07T18:11:17Z
+++

The Shadows slide uses its own camera position (higher, looking down), unlike every other slide. Moving between Shadows and its neighbors (Lights before it, Fog after it) makes the camera swing up or down a lot during the transition.

Steps to reproduce:
1. Open the Introduction to SceneSprockets demo (keynote).
2. Go to Shadows, then advance to Fog (or go back to Lights).

Expected: the camera keeps the same height and angle as on other slides; only the sideways fly changes.
Actual: the camera tilts sharply as it flies.

Related: #326 (Lights to Shadows transition).

## Proposed fix (per schwa)
Like the Physics slide's dice tray: keep the camera at the deck's fixed height and angle, and tilt the Shadows slide's models instead so the shadows on the floor still show.

- `2026-11-07T18:04:49Z`: Scope widened (per schwa): apply this to every slide where it makes sense, not only Shadows. Any slide that needs a different viewing angle should keep the deck's fixed camera height and angle and tilt its models instead, as the Physics slide does with the dice tray.

---

## 335: Keynote Materials slide shows too few objects to be interesting

+++
status: closed
priority: low
kind: enhancement
labels: area:demo, effort:s
created: 2026-11-07T18:04:52Z
updated: 2026-11-07T18:26:45Z
closed: 2026-11-07T18:26:45Z
+++

The keynote's Materials slide shows only a few objects, so it looks sparse and does not show much of what the materials can do.

Expected (per schwa): a more exciting slide with more elements.

---

## 336: No built-in teapot shape

+++
status: closed
priority: low
kind: feature
labels: area:scenegraph, effort:s
created: 2026-11-07T18:04:58Z
updated: 2026-11-07T18:31:27Z
closed: 2026-11-07T18:31:27Z
+++

SceneGraph.Shape has no teapot. The Utah teapot is the usual test object in 3D graphics, but apps and demos that want one must load or build it themselves. The keynote's Shapes slide therefore cannot show one.

## Proposed (per schwa)
- Add a teapot as a built-in shape (.shape(.teapot)).
- Show it on the keynote's Shapes slide. The shapes on that slide could be reordered to fit it; their current sizes are good and should stay.

---

## 337: No spatial acceleration structure for culling, hit testing and queries

+++
status: closed
priority: low
kind: feature
labels: area:scenegraph, effort:l, subtask, bounds
milestone: Performance
created: 2026-11-07T18:39:49Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-20T02:17:22Z
+++

SceneSprockets has no spatial acceleration structure. Queries go through every node or every triangle:

- Frustum culling tests every mesh entry each frame.
- Hit testing walks every node, then every triangle of each mesh it reaches.
- There is no query for nodes in a region (box, sphere) or nearest to a point.

This costs more as scenes grow. Part of #543.

## Proposed design (per schwa)

A new BVH target in SceneSprockets holds both levels, so it can be moved later (for example to SwiftMesh) if that is better:
- Per-mesh triangle BVH, with a query that returns every ray hit (SceneGraph.hitTest can return every hit).
- Node-level bounds hierarchy that follows scene changes (moves, adds, removes), for culling, region queries and the first stage of hit testing.

SwiftMesh's TriangleBVH (nearest hit only) is not extended for now.

Related: #402 (positions re-read per hit test).

- `2026-11-17T19:05:44Z`: Question 1 (decision): Go ahead with the 3-part split (all-hits query in SwiftMesh, per-mesh BVH in hitTest, node-level bounds hierarchy here), including work in the SwiftMesh repo? Recommended: Yes
- `2026-11-20T01:57:11Z`: Answer 1: No (schwa): no SwiftMesh work for now. Both levels (per-mesh triangle BVH with an all-hits query, and the node-level bounds hierarchy) go in a new BVH target in SceneSprockets; it may move later.
- `2026-11-20T02:10:54Z`: Progress: new SceneSprocketsBVH target (static BVH over item boxes: box, frustum and ray queries; c8539a66). hitTest tests only triangles from a cached per-submesh BVH for static meshes (f1bc8833), and only mesh entries whose world bounds the ray enters; new SceneGraph.meshEntries(overlapping:) and meshEntries(in:) (49b5959b). Not done: nearest-to-point query; renderer frustum culling still tests every entry (the index is rebuilt on every revision change, so animated scenes would rebuild it each frame; needs refitting); skinned and morphed entries are never culled by the index.
- `2026-11-20T02:15:00Z`: Measured with Tests/SceneSprocketsTests/HitTestBenchmark.swift (SCENESPROCKETS_BENCHMARK=1, Release, M5 Max): 400 spheres of ~16k triangles, 500 rays. Per ray: before the BVH 108.8 us (115.9 first pass); with it 2.2 us (23.4 first pass, which builds the BVHs). Rays are random per run, so hit counts are not compared.
- `2026-11-20T02:17:22Z`: Done: SceneSprocketsBVH target, BVH-backed hitTest, mesh entry index with box/frustum/ray queries. Remaining work filed as #584, #585, #586.

---

## 338: Level of detail switches meshes abruptly (visible pops)

+++
status: closed
priority: low
kind: enhancement
labels: area:renderer, effort:m
created: 2026-11-07T18:52:49Z
updated: 2026-11-07T23:25:11Z
closed: 2026-11-07T23:25:11Z
+++

When a node with levelsOfDetail crosses a switch distance, its mesh changes from one frame to the next with no transition. The change is easy to see as a pop. The keynote's Level of Detail slide shows it: the shapes move back and forth across both switch distances, and each crossing is abrupt.

The library has no fade or blend between levels and no hysteresis (a node that sits near a switch distance can flip back and forth).

The pop is partly intentional on the slide, because the slide demonstrates the switch. But apps using level of detail have no way to hide it.

Related: SceneKit's SCNLevelOfDetail also switches abruptly; engines often cross-fade or dither between levels.

- `2026-11-07T19:24:49Z`: Looked at it: levels are picked fresh each frame from distance alone (applyLevelsOfDetail), with no state and no transition. Options, which differ a lot in cost: (1) cross-fade by drawing both levels partly transparent across a distance band: cheap, but both meshes are see-through during the fade; (2) dithered (screen-door) fade, the usual engine approach: needs a dither term in the Blinn-Phong, PBR and ShaderMaterial fragment shaders; (3) hysteresis: needs per-node level state; stops flicker near a switch distance but does not hide the pop itself. Punting: this is a design choice.
- `2026-11-07T19:24:49Z`: Question 1 (decision): Which LOD transition should we use: dithered fade in the shaders (best look, touches every material renderer), alpha cross-fade (cheap, see-through during the fade), hysteresis only, or leave abrupt switching as-is (like SceneKit)?

---

## 339: Keynote Blend Modes slide shows only one blend mode

+++
status: closed
priority: low
kind: enhancement
labels: area:demo, effort:s
created: 2026-11-07T18:53:03Z
updated: 2026-11-07T19:19:39Z
closed: 2026-11-07T19:19:39Z
+++

The keynote's Blend Modes slide shows only additive blending (three overlapping colored discs). The library has six blend modes (alpha, add, subtract, multiply, screen, replace), so most are not shown.

The slide also has a turning wireframe sphere behind the discs. It shows fillMode .lines, which is a render state, not a blend mode, so it does not explain anything about blending and is confusing on this slide.

Expected (per schwa): a more exciting slide that shows off the blend modes, and no unrelated content.

---

## 340: Keynote Opacity & Fades slide looks abrupt

+++
status: closed
priority: low
kind: bug
labels: area:demo, effort:s
created: 2026-11-07T18:53:15Z
updated: 2026-11-07T19:15:14Z
closed: 2026-11-07T19:15:14Z
+++

On the keynote's Opacity & Fades slide, the spheres' fades look abrupt rather than smooth.

The slide: six spheres (Blinn-Phong and PBR, alternating) each repeat fadeOut(1 s), fadeIn(1 s), wait(0.5 s), started 0.3 s apart.

Steps to reproduce:
1. Open the Introduction to SceneSprockets demo (keynote).
2. Go to the Opacity & Fades slide and watch the spheres.

Expected: each sphere fades smoothly out and back in.
Actual: the fades look abrupt.

Cause not investigated. Unverified possibilities: linear timing (no easing) makes the start and end of each fade sudden; or the change from opaque (opacity 1) to transparent rendering (opacity below 1) changes how a sphere looks at the moment a fade starts or ends (draw order, PBR faded-material switch).

- `2026-11-07T19:15:14Z`: Measured: a lit sphere at opacity 1 and 0.99 differs by at most 2/255 per channel in both Blinn-Phong and PBR, so the opaque-to-transparent switch causes no pop. Changed the slide's fades to ease in and out (1.2 s each) with a 0.3 s pause while invisible; linear fades that reverse at once were the likely cause. Not checked by eye in the app.

---

## 341: Adding a texture to a material takes too much code

+++
status: closed
priority: medium
kind: enhancement
labels: area:renderer, effort:s
created: 2026-11-07T18:53:39Z
updated: 2026-11-07T18:57:50Z
closed: 2026-11-07T18:57:50Z
+++

Materials support textures, but setting one up is hard:

- BlinnPhongSceneMaterial.Source.texture takes an MTLTexture. There is no way to give an image file URL, CGImage or asset name; apps must create the texture with MTKTextureLoader (and choose sRGB, mipmaps and origin options) themselves.
- PBRSceneMaterial has no texture parameters at all. Apps must build PBRMaterial texture bindings and set the matching uniforms' enabled flags by hand (the demo's DiceStyles.material(mask:normal:) needs about 10 lines per texture).

SceneKit, for comparison: material.diffuse.contents = NSImage(named:) (or a URL, CGImage, color, layer or AVPlayer).

---

## 342: Materials cannot show video

+++
status: closed
priority: low
kind: feature
labels: area:renderer, effort:m
created: 2026-11-07T18:53:39Z
updated: 2026-11-07T19:28:11Z
closed: 2026-11-07T19:28:11Z
+++

There is no way to play a video on a surface (for example a TV screen or a billboard in a scene). Material textures are fixed MTLTextures; nothing updates a texture from an AVPlayer frame by frame, and materials have no notion of a texture that changes every frame.

SceneKit, for comparison: material.diffuse.contents = AVPlayer.

Related: #341 (texture convenience).

- `2026-11-07T19:28:11Z`: Done: VideoTexture (SceneSprockets) wraps an AVPlayer; its texture is stable, so any material slot can use it, and update(atHostTime:) copies the latest frame (call it per frame, e.g. from SceneViewDelegate). VideoTexture.load(contentsOf:device:) sizes it from the video track. The frame copy is unit-tested with a generated pixel buffer; playback through a real AVPlayer and video file was not tested.

---

## 343: Keynote Scene Graph slide has flat lighting and plain spheres

+++
status: closed
priority: low
kind: enhancement
labels: area:demo, effort:s
created: 2026-11-07T18:53:49Z
updated: 2026-11-07T19:24:33Z
closed: 2026-11-07T19:24:33Z
+++

The keynote's Scene Graph slide (a sun with an orbiting planet and moon, showing parent-child transforms) looks dull: the lighting is flat and the sun, planet and moon are plain colored spheres.

Expected (per schwa): a more exciting slide, with better lighting and more interesting bodies, that still shows how children follow their parent's transform.

---

## 344: Keynote title slide: "SceneSprockets" title is too big

+++
status: closed
priority: low
kind: bug
labels: area:demo, effort:xs
created: 2026-11-07T18:53:55Z
updated: 2026-11-07T19:08:53Z
closed: 2026-11-07T19:08:53Z
+++

On the keynote's first slide, the "SceneSprockets" title (font size 1.6) is too big for the frame.

Steps to reproduce:
1. Open the Introduction to SceneSprockets demo (keynote) on slide 1.

Expected: the title fits comfortably, with margin on both sides.
Actual: the title is too big.

---

## 345: Unclear which parts of the keynote demo need code and which could be stored as scene data

+++
status: closed
priority: low
kind: task
labels: area:demo, effort:m
created: 2026-11-07T18:54:14Z
updated: 2026-11-07T19:25:41Z
closed: 2026-11-07T19:25:41Z
+++

The keynote demo builds every slide in Swift (KeynoteDemo.swift is over 1,500 lines). Much of it is static content (shapes, materials, lights, positions, titles, code panels) that SceneArchive could already store, but some needs code (slide transitions, per-frame updates such as boids, physics and fog easing, hit-test reactions, the finale's timing).

There is no inventory of which parts could move into a stored scene definition and which must stay in code, or of what SceneArchive is missing (for example running actions, see #179) to store more of it.

Expected: a list, per slide, of what is data and what needs code, and the archive gaps that block moving data out.

- `2026-11-07T19:25:41Z`: Inventory written: Demo/Packages/SceneSprocketsDemos/KeynoteDataAndCode.md. Main finding: most slides are data plus repeating actions, so saving running actions (#179) would move most of the keynote into stored scenes; per-frame logic, cross-slide timing and SceneView settings remain code.

---

## 346: No scripting: scene logic can only be written in Swift

+++
status: closed
priority: low
kind: feature
labels: area:scenegraph, effort:xl
milestone: Physics-and-Scene
created: 2026-11-07T18:54:15Z
updated: 2026-11-23T02:16:30Z
closed: 2026-11-23T02:16:30Z
+++

All scene behavior (reacting to taps, per-frame updates, custom actions, game logic) must be written in Swift and compiled into the app. There is no way to attach logic to a scene as data, for example in a stored scene file or from a tool like Composer, without rebuilding.

## Proposed (per schwa)
A JavaScript API (for example through JavaScriptCore) so logic can be added to scenes with JavaScript.

Related: #345 (what in the keynote needs code).

- `2026-11-23T02:16:30Z`: this is an ecs problem right now

---

## 347: No hardware ray tracing in the renderer

+++
status: closed
priority: low
kind: feature
labels: area:renderer, effort:xl, deferred
created: 2026-11-07T18:54:26Z
updated: 2026-11-12T04:31:38Z
closed: 2026-11-12T04:31:38Z
+++

The renderer is raster-only. It does not use Metal ray tracing (acceleration structures, intersection functions), so effects that ray tracing does well are missing or approximated: ray-traced shadows (sharp contact and soft area-light shadows without shadow maps), reflections, ambient occlusion, global illumination, and offline path tracing of a scene for reference images.

Starting points in MetalSprocketsExamples: Ray Traced Shadows (hardware-accelerated shadows with acceleration structures), Ray Tracing (Cornell box path tracer), Meadow (ray-traced procedural meadow).

Related: #337 (spatial acceleration structure; Metal acceleration structures could also serve hit testing).

- `2026-11-12T04:31:38Z`: Closed in deferred-issue cleanup: wishful: hardware ray tracing as a whole renderer feature, with no concrete use case or design.

---

## 348: SceneView camera control has no inertia or fly mode

+++
status: open
priority: low
kind: feature
labels: area:ui, effort:m
milestone: Demo
created: 2026-11-07T19:00:30Z
updated: 2026-11-23T02:14:51Z
+++

SceneView's camera control (#312) has no configurable inertia and no pan-only mode, which SCNCameraController offers. Orbit coasts, but pan and zoom stop as soon as the gesture ends. Fly mode is done (#313).

Both parts need Interaction3D: InteractiveCameraModifier hard-codes momentum per gesture, and InteractiveCameraMode has only turntable and arcball. Its RTSMovementModifier pans and coasts, but drives an RTSCameraPose, not SceneView's camera matrix.

Decided (2026-11-23): add per-gesture momentum flags and a .pan mode to Interaction3D (and release it), exposed as CameraControl.inertia and CameraControl.Mode.pan.

Open question: should pan and zoom coast by default, like orbit? Proposed: yes, matching SCNCameraController.

---

## 349: SignedDistanceShape meshing is too slow to rebuild while a shape moves

+++
status: closed
priority: medium
kind: enhancement
labels: area:addons, effort:m
created: 2026-11-08T03:32:43Z
updated: 2026-11-08T03:34:47Z
closed: 2026-11-08T03:34:47Z
+++

SignedDistanceShape.surface(cellSize:) / makeMesh(device:cellSize:) take far too long for shapes that change, such as metaballs moving every frame. Even small shapes take tens to hundreds of milliseconds in Release and seconds in Debug.

Measured on this Mac (swift test, one call each):

| Shape | cellSize | Triangles | Debug | Release |
|---|---|---|---|---|
| sphere r=1 | 0.1 | 10,950 | 0.14 s | 5 ms |
| sphere r=1 | 0.05 | 44,598 | 0.62 s | 23 ms |
| sphere r=1 | 0.025 | 179,760 | 2.97 s | 131 ms |
| 6 spheres, smooth union 0.6 | 0.1 | 31,550 | 1.33 s | 51 ms |
| 6 spheres, smooth union 0.6 | 0.05 | 125,921 | 5.91 s | 243 ms |
| 6 spheres, smooth union 0.6 | 0.025 | 505,570 | 27.98 s | 1.31 s |

Expected: a few metaballs can be re-meshed every frame (under a few ms) at a cell size that looks smooth.
Actual: 51-243 ms in Release for 6 blobs at usable cell sizes, so animated SDF shapes are not practical; Debug builds are about 20x slower again.

Observations (not profiled): the distance function is evaluated at every grid corner of the whole bounding box, and normal(at:) (6 more evaluations) runs once per output vertex and once per triangle. Time grows with the cube of size/cellSize.

Part of #316.

- `2026-11-08T03:34:47Z`: Obsolete: the CPU-meshed SignedDistanceShape was removed; #316 will raymarch on the GPU instead.
- `2026-11-12T04:33:34Z`: Moved to SceneSprocketsAddOns #11 (closed there too).

---

## 350: SignedDistanceShape meshes do not share vertices

+++
status: closed
priority: low
kind: enhancement
labels: area:addons, effort:s
created: 2026-11-08T03:32:43Z
updated: 2026-11-08T03:34:48Z
closed: 2026-11-08T03:34:48Z
+++

makeMesh(device:cellSize:) emits three new vertices for every triangle; neighboring triangles never share a vertex. A sphere at cellSize 0.025 has 179,760 triangles and therefore 539,280 vertices, about six times more than a mesh with shared vertices would need. This makes the meshes large in memory and adds work for every vertex that is drawn or deformed, and it adds normal evaluations to meshing time (see the meshing speed issue).

Part of #316.

- `2026-11-08T03:34:47Z`: Obsolete: the CPU-meshed SignedDistanceShape was removed; #316 will raymarch on the GPU instead.
- `2026-11-12T04:33:34Z`: Moved to SceneSprocketsAddOns #12 (closed there too).

---

## 351: No heightmap terrain in SceneSprocketsAddOns

+++
status: closed
priority: low
kind: feature
labels: area:addons, effort:l, subtask, deferred
created: 2026-11-08T03:35:03Z
updated: 2026-11-12T04:33:35Z
closed: 2026-11-12T04:33:35Z
+++

SceneSprockets cannot build a landscape from a heightmap: there is no terrain mesh made from height data (an image or a height array) with level of detail for large areas. Documentation/Features.md lists 'Terrain / heightmaps' as not done.

Part of #315.

- `2026-11-12T04:33:34Z`: Moved to SceneSprocketsAddOns #13.
- `2026-11-12T04:33:35Z`: Moved to SceneSprocketsAddOns #13.

---

## 352: No voxel worlds in SceneSprocketsAddOns

+++
status: closed
priority: low
kind: feature
labels: area:addons, effort:l, subtask, deferred
created: 2026-11-08T03:35:03Z
updated: 2026-11-12T04:31:40Z
closed: 2026-11-12T04:31:40Z
+++

SceneSprockets cannot show voxel worlds (a 'Minecraft lite'): there are no chunked block grids with meshing, editing and texturing. Starting point: the Voxel example in MetalSprocketsExamples (compute-raymarched voxel volumes) and its MagicaVoxel .vox loader, MetalSprocketsExamples/Packages/MetalSprocketsExamples/Sources/MetalSprocketsExamples/Demos/VoxelDemo/.

Part of #315.

- `2026-11-12T04:31:40Z`: Closed in deferred-issue cleanup: wishful: voxel worlds, with no concrete use case in SceneSprockets.
- `2026-11-12T04:33:35Z`: Moved to SceneSprocketsAddOns #14 (closed there too).

---

## 353: SceneSprocketsAddOns has its own point cloud instead of MetalSprocketsAddOns' PointCloud

+++
status: closed
priority: low
kind: task
labels: area:addons, effort:m
created: 2026-11-08T03:48:56Z
updated: 2026-11-08T04:05:14Z
closed: 2026-11-08T04:05:14Z
+++

SceneSprocketsAddOns.PointCloud (#321) is a point renderer written for SceneSprockets: a .point-primitive mesh drawn by a ShaderMaterial with new shaders in SceneSprocketsShaders (PointCloud.metal). MetalSprocketsAddOns, which SceneSprockets already depends on, has its own point cloud pipeline (Pipelines/PointCloud.swift: PointCloudRasterizePass, PointCloudResolvePipeline, PointCloudPointFunction, with shaders in MetalSprocketsAddOnsShaders). So there are two point cloud implementations, and the SceneSprockets one does not use the existing one.

## Proposed fix (per schwa)
Use the point cloud in MetalSprocketsAddOns, not the one SceneSprockets rolled itself.

Related: #321.

- `2026-11-08T04:05:14Z`: Done: SceneSprocketsAddOns.PointCloud now draws with MetalSprocketsAddOns' compute rasterizer. New PointCloudMaterial (points buffer of PointCloudPoint, size, size units, shape) and PointCloudRenderer (SceneGraphPrePassRenderer: one PointCloudRasterizePass per node before the scene pass, PointCloudResolvePipeline in the scene pass, reverse-Z). Removed the ShaderMaterial version and PointCloud.metal from SceneSprocketsShaders. Needs Apple GPU family 8+; otherwise not drawn. Tests: disc size/color, node transform, packed point data.
- `2026-11-12T04:33:36Z`: Moved to SceneSprocketsAddOns #15 (closed there too).

---

## 354: Node(shape:material:device:) requires a MTLDevice

+++
status: closed
priority: medium
kind: enhancement
labels: effort:m, area:scenegraph
created: 2026-11-10T17:29:35Z
updated: 2026-11-10T18:20:55Z
closed: 2026-11-10T18:20:55Z
+++

The `SceneGraph.Node(parent:label:shape:material:device:trs:)` convenience init needs a device because it builds the `MetalMesh` for the shape inside the node init:

```swift
let box = SceneGraph.Node(parent: root, shape: .box(), material: material, device: device)
```

Nodes are not GPU objects and should not need a device. `MetalMesh` and `PBRMaterial` need one by design (SwiftMesh#188 and MetalSprocketsPBR#23 were closed as won't fix).

The node also stores the device (`shapeStorage`) so that setting `shape` later can rebuild the mesh.

- `2026-11-10T17:36:20Z`: Part of #360 (architecture: scene construction is coupled to MTLDevice; see the constraint about creating GPU resources up front).
- `2026-11-10T17:45:53Z`: Tried: lazy device for Node(shape:). Punting: Node.Content.mesh holds a MetalMesh, which needs a device to exist (SwiftMesh#188). Bounds, hit tests, flatten, subdivision and deformation all read it synchronously, so a lazy form means a new core content type, which is #360. Unblocker: decide the device-free mesh representation (SwiftMesh change, or a SceneSprockets CPU-mesh content case resolved per device at render).
- `2026-11-10T18:20:56Z`: Fixed by using one global Metal device; device parameters removed from the API.

---

## 355: PBR material construction requires a MTLDevice

+++
status: closed
priority: medium
kind: enhancement
labels: effort:m, area:renderer
created: 2026-11-10T17:31:50Z
updated: 2026-11-10T17:50:36Z
closed: 2026-11-10T17:50:36Z
+++

Creating PBR materials requires passing a device:

- `PBRSceneMaterial(device:baseColor:metallic:roughness:)` and the `textures:` variant (`Sources/SceneSprocketsPBR/PBRSceneGraph.swift:58, 96`)
- `PBRMaterial(..., device:)`, `PBRMaterial.placeholderBinding(device:)`, `PBRMaterial.Binding(texture:samplerDescriptor:device:)`
- `PBRSceneMaterial.faded(_:device:)`

Every material created in a scene has to carry a device through. Related: #354.

## Proposed fix (per schwa)
Resolve the MTLDevice when the scene is placed in a RenderView (or other render context) instead of at construction time.

- `2026-11-10T17:36:21Z`: Part of #360 (architecture: scene construction is coupled to MTLDevice; see the constraint about creating GPU resources up front).
- `2026-11-10T17:45:53Z`: Tried: device-free PBRSceneMaterial inits. Punting: PBRSceneMaterial wraps PBRMaterial, which builds its resource buffer and samplers at init (MetalSprocketsPBR#23). About 70 call sites read .pbrMaterial directly. Unblocker: decide whether PBRMaterial becomes device-free upstream, or PBRSceneMaterial stores a description and makes a PBRMaterial per device at render (#360).
- `2026-11-10T17:50:36Z`: Won't fix: MetalMesh, PBRMaterial and textures are GPU types and are meant to need a device. Nodes are not. See #354.

---

## 356: Material texture loading requires a MTLDevice

+++
status: closed
priority: medium
kind: enhancement
labels: effort:m, area:assets
created: 2026-11-10T17:31:50Z
updated: 2026-11-10T17:50:37Z
closed: 2026-11-10T17:50:37Z
+++

Loading textures for materials requires passing a device:

- `MaterialTexture.load(contentsOf:device:)` and the cgImage / named-resource variants (`Sources/SceneSprockets/MaterialTexture.swift`)
- `.texture(contentsOf:device:)` on Blinn-Phong material properties
- `VideoTexture(player:width:height:device:)` (`Sources/SceneSprockets/VideoTexture.swift:30`)

Related: #354.

## Proposed fix (per schwa)
Resolve the MTLDevice when the scene is placed in a RenderView (or other render context) instead of at construction time.

- `2026-11-10T17:36:21Z`: Part of #360 (architecture: scene construction is coupled to MTLDevice; see the constraint about creating GPU resources up front).
- `2026-11-10T17:45:53Z`: Punting: MTLTexture is device-bound by nature. A lazy form needs a texture source (URL, CGImage, asset name) that renderers resolve with context.device, plus caching and archive support. That's a design decision under #360. Unblocker: confirm that MaterialTexture should become a source description resolved at render.
- `2026-11-10T17:50:37Z`: Won't fix: MetalMesh, PBRMaterial and textures are GPU types and are meant to need a device. Nodes are not. See #354.

---

## 357: PBRMaterialRenderer requires a MTLDevice at init

+++
status: closed
priority: medium
kind: enhancement
labels: effort:s, area:renderer
created: 2026-11-10T17:31:50Z
updated: 2026-11-10T17:45:14Z
closed: 2026-11-10T17:45:14Z
+++

`PBRMaterialRenderer(device:)` (`Sources/SceneSprocketsPBR/PBRSceneGraph.swift:280`) requires a device, unlike `BlinnPhongMaterialRenderer()` and `ShaderMaterialRenderer()`. Renderer lists end up like:

```swift
renderers: [BlinnPhongMaterialRenderer(), PBRMaterialRenderer(device: device)]
```

Related: #354.

## Proposed fix (per schwa)
Resolve the MTLDevice when the scene is placed in a RenderView (or other render context) instead of at construction time.

- `2026-11-10T17:36:21Z`: Part of #360 (architecture: scene construction is coupled to MTLDevice; see the constraint about creating GPU resources up front).

---

## 358: Model loaders require a MTLDevice

+++
status: closed
priority: medium
kind: enhancement
labels: effort:l, area:assets
created: 2026-11-10T17:31:50Z
updated: 2026-11-10T17:50:37Z
closed: 2026-11-10T17:50:37Z
+++

Loading models requires a device:

- `ModelIOSceneGraph(url:device:)` / `(asset:device:)`
- `GLTFAsset(url:device:)` followed by `.makeSceneGraph(device:)` — the device is passed twice
- `SceneArchive` decoding (via `SceneArchiveContext`)

Related: #354.

## Proposed fix (per schwa)
Resolve the MTLDevice when the scene is placed in a RenderView (or other render context) instead of at construction time.

- `2026-11-10T17:36:21Z`: Part of #360 (architecture: scene construction is coupled to MTLDevice; see the constraint about creating GPU resources up front).
- `2026-11-10T17:45:53Z`: Punting: loaders output MetalMesh and PBRMaterial, so they stay device-bound until SwiftMesh#188 and MetalSprocketsPBR#23 (or the in-repo alternative in #360) land. The duplicate device in GLTFAsset(url:device:).makeSceneGraph(device:) could be fixed alone. Should I do just that part?
- `2026-11-10T17:50:37Z`: Won't fix: MetalMesh, PBRMaterial and textures are GPU types and are meant to need a device. Nodes are not. See #354.

---

## 359: Composer material editing threads MTLDevice through every edit

+++
status: closed
priority: medium
kind: enhancement
labels: effort:s, area:composer
depends: 355
created: 2026-11-10T17:31:51Z
updated: 2026-11-10T17:50:37Z
closed: 2026-11-10T17:50:37Z
+++

In `SceneSprocketsComposerSupport`, material edits require a device on every call:

- `MaterialEdit.applying(_:to:device:)`
- `EditorModel.editedPBR(_:device:)`
- `EditorModel.converted(color:to:device:)`

Related: #354.

## Proposed fix (per schwa)
Resolve the MTLDevice when the scene is placed in a RenderView (or other render context) instead of at construction time.

- `2026-11-10T17:36:21Z`: Part of #360 (architecture: scene construction is coupled to MTLDevice; see the constraint about creating GPU resources up front).
- `2026-11-10T17:45:53Z`: Punting: blocked on #355. Composer edits build new PBRMaterials, which need a device until PBR materials are device-free. Removed the unused EditorModel.init(device:) parameter as part of #357.
- `2026-11-10T17:50:38Z`: Won't fix: MetalMesh, PBRMaterial and textures are GPU types and are meant to need a device. Nodes are not. See #354.

---

## 360: Scene construction is coupled to MTLDevice

+++
status: closed
priority: medium
kind: task
labels: effort:xl, area:scenegraph
created: 2026-11-10T17:36:18Z
updated: 2026-11-10T17:50:38Z
closed: 2026-11-10T17:50:38Z
+++

Building a scene (nodes, meshes, materials, textures, loaded models) requires a `MTLDevice` up front, so the device is threaded through nearly every construction API. See #354, #355, #356, #357, #358, #359.

## Constraint
Several of these create GPU resources eagerly at construction time:

- Texture loading (`MTKTextureLoader`) and `VideoTexture` allocate textures immediately.
- Model loaders (ModelIO, GLTF, SceneArchive) build `MetalMesh`es and textures while parsing.
- `Shape` → `MetalMesh` conversion allocates buffers at node init.
- PBR materials create placeholder texture bindings at init.

Getting the device later (e.g. from the RenderView, as proposed in #354) means these would need to create GPU resources later, when the scene is first drawn. Otherwise they still need a device up front, or a fallback to a default device.

## Open questions
- Which types can hold CPU-side data and create GPU resources on first render?
- What happens when the same scene is shown in two views with different devices?
- Is falling back to `MTLCreateSystemDefaultDevice()` acceptable when no device is given?

- `2026-11-10T17:45:53Z`: Progress: #357 is done. SceneGraphRenderContext now carries the RenderView's device (@MSEnvironment(\.device)), so renderers can make GPU resources at draw time. Upstream blockers filed: SwiftMesh#188 (MetalMesh) and MetalSprocketsPBR#23 (PBRMaterial).
- `2026-11-10T17:50:38Z`: Won't fix: MetalMesh, PBRMaterial and textures are GPU types and are meant to need a device. Nodes are not. See #354.

---

## 361: Node(parent:) init attaches as a side effect, forcing `_ =` at call sites

+++
status: closed
priority: low
kind: enhancement
created: 2026-11-10T18:29:58Z
updated: 2026-11-10T18:38:12Z
closed: 2026-11-10T18:38:12Z
+++

Creating a node with `parent:` adds it to the parent inside the initializer. When the caller does not need the node, Swift warns about the unused result, so call sites write `_ =`:

```swift
_ = SceneGraph.Node(parent: root, label: "Sphere", shape: .sphere(radius: 1), material: material)
```

There were 179 `_ = SceneGraph.Node(parent:` occurrences in Tests and Examples. Initializers cannot be marked `@discardableResult`, and an initializer with a side effect on another object is surprising.

- `2026-11-10T18:38:12Z`: Fixed: Node initializers no longer take parent:; addChild returns the child.

---

## 362: SceneView.Options names are inconsistent (.allowsCameraControl vs .autoenablesDefaultLighting)

+++
status: closed
priority: low
kind: enhancement
labels: effort:s, area:ui
depends: 369
created: 2026-11-10T18:37:02Z
updated: 2026-11-12T03:09:22Z
closed: 2026-11-12T03:09:22Z
+++

The two `SceneView.Options` follow different naming patterns:

```swift
SceneView(sceneGraph: sceneGraph, options: [.allowsCameraControl, .autoenablesDefaultLighting], renderers: [...])
```

- `.allowsCameraControl`: "allows" + noun phrase.
- `.autoenablesDefaultLighting`: a run-together "autoenables" verb.

Both are boolean switches that turn on a SceneView behavior, but they read as if they come from different APIs. `autoenables` is also an unusual word that is hard to guess or find with autocomplete.

Both names are copied from SceneKit (`SCNView.allowsCameraControl`, `SCNView.autoenablesDefaultLighting`), which explains the mismatch but means the inconsistency comes along with them.

- `2026-11-11T15:58:23Z`: Related: #369 (SceneView configuration).
- `2026-11-11T16:14:42Z`: Auto-fixer run: punted. Renaming the options is a naming decision, and 369-Q1 proposes replacing Options with view modifiers, which would remove these names entirely. Unblocker: answer 369-Q1; if Options stays, pick names (e.g. .allowsCameraControl + .usesDefaultLighting).
- `2026-11-12T03:09:22Z`: Obsolete after #369: SceneView.Options is gone; the switches are now consistently named methods (sceneCameraControl(), sceneDefaultLighting(), sceneStatistics(), sceneFrameTiming(), sceneReadableDrawable()).

---

## 363: Compare SceneView's API with SwiftUI SceneView, Map and WebView

+++
status: open
priority: low
kind: task
labels: effort:s, area:ui, research
milestone: Demo
created: 2026-11-10T18:37:12Z
updated: 2026-11-23T02:14:51Z
+++

SceneView takes most of its configuration as initializer arguments and an `Options` option set:

```swift
SceneView(sceneGraph: sceneGraph, options: [.allowsCameraControl, .autoenablesDefaultLighting], renderers: [BlinnPhongMaterialRenderer()], shadows: shadows)
```

Apple's SwiftUI views that show complex models use different patterns. Review them and record what SceneView could learn:

- SceneKit's SwiftUI `SceneView`
- MapKit's SwiftUI `Map` (camera position binding, content builder, `.mapStyle`, `.mapControls`, map-specific modifiers)
- WebKit's SwiftUI `WebView` / `WebPage` (observable page model, view modifiers)

Areas to look at: initializer shape, model ownership (observable model vs. value), bindings for camera and selection, result-builder content, environment-based configuration through view modifiers, and option sets vs. separate modifiers. Related: #362.

---

## 364: Investigate a result-builder API for building node trees

+++
status: open
priority: low
kind: task
labels: effort:m, area:scenegraph, research
milestone: Physics-and-Scene
created: 2026-11-10T18:39:06Z
updated: 2026-11-23T02:14:13Z
+++

Building a hierarchy today means making each node and attaching it to its parent one at a time:

```swift
let root = SceneGraph.Node(label: "Root")
let planet = root.addChild(SceneGraph.Node(shape: .sphere(radius: 1), material: blue))
let moonPivot = planet.addChild(SceneGraph.Node(label: "Moon Pivot"))
moonPivot.addChild(SceneGraph.Node(shape: .sphere(radius: 0.3), material: grey))
```

The tree shape is only implied by which variable each `addChild` is called on. Investigate a result-builder style where the code nests like the tree:

```swift
let root = Node(label: "Root") {
    Node(shape: .sphere(radius: 1), material: blue) {
        Node(label: "Moon Pivot") {
            Node(shape: .sphere(radius: 0.3), material: grey)
        }
    }
    Node(shape: .floor(), material: grey)
}
```

Questions to answer:
- How to get a reference to a node inside the builder (for actions, constraints such as `lookAt(target:)`, or later changes).
- `if`, `for` and optional support in the builder.
- How transforms, actions and constraints attach (initializer arguments vs. modifier-style methods).
- How it fits with the existing `children:` initializer parameter.

Related: #361, #363.

---

## 365: SceneView debug options cannot be turned on from environment variables

+++
status: closed
priority: low
kind: enhancement
labels: effort:s, area:ui
created: 2026-11-10T18:40:38Z
updated: 2026-11-11T16:13:36Z
closed: 2026-11-11T16:13:36Z
+++

The debug-oriented `SceneView.Options` can only be set in code:

- `.showsStatistics`
- `.showsFrameTiming`
- `.disablesFramebufferOnly`

To turn one on for a run (for example in a demo, a test app, or a GPU capture) you have to edit and rebuild the call site.

MetalSprockets already lets some RenderView debug settings come from environment variables through `SystemEnvironment` (for example `MS_RENDERVIEW_LOG_FRAME`, `MS_LOGGING`, `MS_VERBOSE`, `MS_FATALERROR_ON_THROW`), with view modifiers overriding the default. SceneView options have no equivalent.

- `2026-11-11T16:13:37Z`: SS_SHOWS_STATISTICS, SS_SHOWS_FRAME_TIMING and SS_DISABLES_FRAMEBUFFER_ONLY (read through MetalSprockets' SystemEnvironment) add the matching SceneView.Options to whatever the call site passes.

---

## 366: Concentric banding artifacts on ground plane in SceneSprocketTutorials example

+++
status: closed
priority: medium
kind: bug
labels: effort:m, area:renderer
created: 2026-11-10T20:24:01Z
updated: 2026-11-11T16:04:30Z
closed: 2026-11-11T16:04:30Z
+++

The ground plane in Examples/SceneSprocketTutorials shows visible banding: wide concentric arc-shaped bands around the point light, plus fine stripe/moiré lines across the whole plane, most visible in the lower (near-camera) area.

Steps to reproduce:
1. Build and run Examples/SceneSprocketTutorials.
2. Look at the lit ground plane under the sphere light.

Expected: smooth lighting gradient across the plane.
Actual: stepped concentric bands and fine striping across the plane.

Screenshot: ~/Library/Application Support/CleanShot/media/media_I9GDftQ8kv/Screenshot 2026-11-10 at 12.23.31@2x.png

- `2026-11-11T16:04:30Z`: Shadow acne: with softness > 1 the PCF kernel compares the receiver depth against texels up to softness away, which the fixed slope bias did not cover, so the floor shadowed itself. Slope bias now scales with softness.

---

## 367: Building a light, camera or shape node takes too many words

+++
status: closed
priority: medium
kind: enhancement
labels: effort:m, area:scenegraph
created: 2026-11-11T15:54:40Z
updated: 2026-11-12T01:28:33Z
closed: 2026-11-12T01:28:33Z
+++

Making a common node needs deeply nested initializers and a second statement to place it. The tutorials, the demo app and Composer each wrote their own helpers to hide this.

```swift
let fill = root.addChild(SceneGraph.Node(label: "Fill", content: .light(Light(type: .point, intensity: 15, range: 50, castsShadow: false))))
fill.transform.translation = [-5, 4, 4]

let camera = root.addChild(SceneGraph.Node(label: "Camera", content: .camera(SceneView.defaultCamera)))
camera.transform.translation = [0, 2, 6]
camera.look(at: .zero)
```

What is wrong:

- A light or camera node needs `SceneGraph.Node(content: .light(Light(type: ...)))`: three nested initializers.
- Placing a node in one expression needs `transform: .init(translation: p)`. Most code instead sets `.transform.translation = ` on the line after creation (96 times in the repository).
- Aiming a node (camera, spot or directional light) has no `Transform3D` form. Code builds a look-at matrix and wraps it: `Transform3D(storing: .camera(eye:target:))` or a local `pose(eye:target:)` helper (about 24 sites), or places the node and then calls `look(at:)`.
- `Camera(projection: PerspectiveProjection(verticalAngleOfView: ...))` appears 50 times. There is no shorter way to say "a perspective camera".
- The tutorials use `SceneView.defaultCamera` as a general-purpose camera. It is a view constant, used during scene construction (15 uses).
- `Light.spot(...)` exists, but there is no `.point` or `.directional`, and `.spot` has no `castsShadow` parameter.

Helpers written to work around this:

- `Examples/SceneSprocketTutorials/SceneSprocketTutorials/Helpers.swift`: `addShape(_:_:at:)`
- `Examples/SceneSprocketsDemo/.../Demo.swift`: `Node.camera(_:fieldOfView:eye:target:)`, `Node.pointLight(_:at:color:intensity:)`
- `SceneSprocketsComposer/.../EditorModel.swift`: `addShape(_:label:)`

Expected: the tutorials build their scenes with library API only, with no local helper file.

Related: #364, #106, #372 (closed: `Node.transform: Transform3D` is now the single local transform, so a separate stored `position` would be an alias of `transform.translation`).

- `2026-11-11T15:55:13Z`: Related: #364 (result-builder API for node trees) covers the tree-shape part of the same problem.
- `2026-11-11T16:04:44Z`: Question 1 (design): Proposed API — approve or amend? (1) Node gains 'position: SIMD3<Float>' (get/set via trs.translation) and every Node init gets an optional 'position:' parameter. (2) Static factories on SceneGraph.Node: .light(_ light:, label:, position:, lookAt:), .camera(_ camera: = .perspective(), label:, position:, lookAt:). (3) Light gains .point(...), .directional(...) factories and .spot gets castsShadow. (4) Camera gains .perspective(fieldOfView: Angle = 60°, zClip:) and .orthographic(...); SceneView.defaultCamera becomes Camera.default (old name deprecated). (5) Node.addChild stays; no addShape helper — use addChild(Node(shape:material:position:)). Tutorials and GettingStarted then drop Helpers.addShape.
- `2026-11-11T16:04:44Z`: Auto-fixer run: punted. Every fix here adds or renames public API (factories, a position property, moving SceneView.defaultCamera), which is a design decision. Unblocker: answer 367-Q1 (approve or amend the proposed API).
- `2026-11-12T00:10:25Z`: Answer 1: Superseded by 367-Q2: #372 made Node.transform: Transform3D the only local transform, so the proposed position property would be an alias.
- `2026-11-12T00:10:25Z`: Question 2 (design): Updated proposal after #372 — approve or amend? (1) No stored position property (it would alias transform.translation). (2) Transform3D gains a look-at initializer, e.g. Transform3D(position:lookingAt:up:), stored as components, replacing Transform3D(storing: .camera(eye:target:)) and the local pose(eye:target:) helpers. (3) Factories on SceneGraph.Node: .light(_ light:, label:, transform:) and .camera(_ camera: = .perspective(), label:, transform:), so a placed, aimed light is one expression: root.addChild(.light(.point(intensity: 15), transform: .init(position: [-5, 4, 4], lookingAt: .zero))). (4) Light gains .point(...) and .directional(...) factories; .spot gets castsShadow. (5) Camera gains .perspective(fieldOfView: Angle = .degrees(60), zClip:) and .orthographic(...); SceneView.defaultCamera becomes Camera.default (old name deprecated). (6) No addShape helper: addChild(Node(shape:material:transform: .init(translation: p))). The tutorial Helpers.swift and the demo's Node.camera/pointLight helpers are deleted.
- `2026-11-12T00:12:20Z`: Answer 2: Approved in full (per schwa): (1) no position property; (2) look-at initializer lives in GeometryLite3D as Transform3D(position:lookingAt:up:), filed as GeometryLite3D #56; (3) add Node.light(_:label:transform:) and Node.camera(_:label:transform:); (4)+(5) add Light.point/.directional, castsShadow on .spot, Camera.perspective/.orthographic, and move SceneView.defaultCamera to Camera.default (old name deprecated); (6) no addShape helper, delete the tutorial and demo helpers.
- `2026-11-12T00:12:21Z`: Part (2) depends on GeometryLite3D #56 (Transform3D look-at initializer). The rest can land first.
- `2026-11-12T01:28:33Z`: Done: Node.light/.camera factories, Light.point/.directional (+castsShadow on .spot), Camera.perspective/.orthographic/.default (SceneView.defaultCamera deprecated), and Transform3D(position:lookingAt:up:) from GeometryLite3D #56. Tutorials and demo use them; addShape and the demo Node.camera/pointLight helpers are gone. The tutorials' material() helper remains until #368.

---

## 368: Materials are verbose to create and inconsistent between families

+++
status: closed
priority: medium
kind: enhancement
labels: effort:l, area:renderer
created: 2026-11-11T15:54:41Z
updated: 2026-11-12T04:20:05Z
closed: 2026-11-12T04:20:05Z
+++

The three material families (Blinn-Phong, PBR, ShaderMaterial) have different construction rules, and the simple case is long in each.

What is wrong:

- `BlinnPhongSceneMaterial(ambient:diffuse:specular:shininess:)` has four required arguments with no defaults (85 uses). A plain colored material cannot be made from a color alone. The tutorials (`material(_:shininess:opacity:emission:)`) and the demo (`BlinnPhongSceneMaterial.plastic`) both wrap it.
- `PBRSceneMaterial(baseColor:metallic:roughness:)` throws, for a material with no textures. The throw comes from GPU buffer creation at init. There are 30 `try PBRSceneMaterial(` call sites.
- `ShaderMaterial.normals()` and `ShaderMaterial.rim(color:)` throw too.
- Colors are `SIMD3<Float>` in Blinn-Phong and `Light`, but `SIMD4<Float>` in PBR and `Fog`.
- Names differ: `BlinnPhongSceneMaterial`, `PBRSceneMaterial`, but `ShaderMaterial`.
- The `Material` protocol must be written `SceneSprockets.Material` to avoid an ambiguity (55 times), including in the tutorial helper.
- `BlinnPhongSceneMaterial.normalMap` is a raw `MTLTexture?`. The other channels use `Source`.
- `BlinnPhongSceneMaterial` is declared in `BlinnPhongMaterialRenderer.swift`.

Expected: a plain colored material of any family is one short, non-throwing expression, and the families agree on naming and color types.

Related: #355, #356, #360.

- `2026-11-11T16:04:54Z`: Question 1 (design): Proposed API — approve or amend? (1) BlinnPhongSceneMaterial gets a convenience init(color: SIMD3<Float>, shininess: Float = 32, opacity: Float = 1, emission: SIMD3<Float> = .zero) with ambient = color*0.3, specular 0.5. (2) PBRSceneMaterial(baseColor:metallic:roughness:) stops throwing: GPU buffers are created lazily by PBRMaterialRenderer. Same for ShaderMaterial.normals()/rim(). (3) Colors: keep SIMD3 for RGB everywhere and add a separate opacity: Float to PBR (instead of SIMD4 baseColor)? (4) Rename for consistency: ShaderMaterial -> ShaderSceneMaterial, or drop 'Scene' from all three (BlinnPhongMaterial, PBRMaterial clashes with MetalSprocketsPBR)? (5) Rename the Material protocol to SceneMaterial to remove the SceneSprockets.Material ambiguity. (6) normalMap becomes a Source-like texture reference.
- `2026-11-11T16:04:55Z`: Auto-fixer run: punted. Fixes rename public types, change throwing initializers and color types — design decisions. Unblocker: answer 368-Q1.
- `2026-11-12T02:14:58Z`: Answer 1: works for me
- `2026-11-12T02:57:21Z`: Question 2 (design): normalMap: BlinnPhongSceneMaterial.normalMap is a raw MTLTexture? while other channels are Source (.color / .texture(texture, sampler, tint)). Make it a Source? (a .color normal is meaningless), or add a small TextureSource {texture, sampler} used by normalMap (and by Source.texture), or leave it as MTLTexture? and close #368?
- `2026-11-12T02:57:21Z`: Done in this commit: SceneMaterial rename, BlinnPhongSceneMaterial(color:...), non-throwing PBRSceneMaterial/ShaderMaterial samples with RGB + opacity, tutorial helper removed. Names kept per 370-Q2 (c) because BlinnPhongMaterial/PBRMaterial exist elsewhere. Remaining: normalMap shape (368-Q2).
- `2026-11-12T04:12:54Z`: Answer 2: yeah a source
- `2026-11-12T04:20:06Z`: Per 368-Q2: normalMap is a Source. Texture tint scales the decoded normal; .color is a constant tangent-space normal. Old archives (bare texture reference) still load.

---

## 369: SceneView initializer has 21 parameters and configuration is split three ways

+++
status: closed
priority: medium
kind: enhancement
labels: effort:l, area:ui
created: 2026-11-11T15:54:42Z
updated: 2026-11-12T03:09:10Z
closed: 2026-11-12T03:09:10Z
+++

`SceneView.init` takes 21 parameters. Configuration is split between initializer arguments, the `Options` option set, and one environment modifier (`sceneCameraControl`), with no clear rule for which goes where.

What is wrong:

- Five camera parameters: `pointOfView`, `cameraMatrix`, `cameraTarget`, `defaultCamera`, `camera`. How they interact is explained only in a long doc comment.
- Two tap callbacks: `onTap` and `onTapAt`.
- `closuresID` exists only so SceneView can compare itself when it holds closures. It is an implementation concern in the public initializer.
- `renderers:` is required at every call site (76 uses), usually as `[BlinnPhongMaterialRenderer()]`. A mesh whose material type has no renderer is skipped with no warning.
- Shadows need a `SceneGraphShadows` class instance held in `@State` (41 uses), even when the caller only wants default shadows.
- `debugMode`, `materialChannel`, `decorations`, `overlay` and `manipulator` are editor features in the same initializer as the beginner path.
- `SceneViewDelegate` methods are all named `sceneView(...)` but take no view, and differ only by argument label.
- Parameter order follows history, not importance. A comment in the initializer explains that `decorations` sits after `onTap` so a trailing closure still means `onTap`.

Expected: the simple case stays short, and advanced configuration has one consistent mechanism.

Related: #362, #363, #365, #248.

- `2026-11-11T15:55:12Z`: Related: #362 (option names), #363 (comparison with Apple's SwiftUI views), #365 (debug options from environment variables). Each covers one part of this issue.
- `2026-11-11T16:13:47Z`: Question 1 (design): Proposed direction — approve or amend? Keep a short init: SceneView(_ sceneGraph:, pointOfView: = nil, renderers: = [default Blinn-Phong]) and move everything else to view modifiers, like Map/WebView: .sceneCameraControl(...) (exists), .sceneShadows(_:), .sceneAudio(_:), .sceneDelegate(_:), .scenePlaying(_:), .sceneCamera(matrix: Binding, target:, override:), .onSceneTap { hit in } / .onSceneTap { point, viewport, hit in }, .sceneManipulator(_:), .sceneDecorations {...}, .sceneOverlay {...}, .sceneDebugMode(_:), .sceneMaterialChannel(_:), .sceneStatistics(), .sceneFrameTiming(); Options is removed (or kept only as a deprecated shim). closuresID becomes internal (closures in modifiers compared via an explicit id parameter on the modifier). Also: should a mesh whose material type has no renderer log a one-time warning?
- `2026-11-11T16:13:47Z`: Auto-fixer run: punted. Restructuring SceneView's public configuration (init vs. modifiers vs. Options) is an API design decision that also settles #362 and #363. Unblocker: answer 369-Q1.
- `2026-11-12T02:15:08Z`: Answer 1: works for me
- `2026-11-12T03:09:11Z`: Per 369-Q1: SceneView(_:pointOfView:renderers:) plus scene… configuration methods (returning a configured copy, so SceneView's Equatable skipping from #235 keeps working); Options and closuresID removed, each closure modifier takes its own id; a one-time log warning for meshes whose material has no renderer. Not done: renderers cannot default to Blinn-Phong, because SceneView's module does not depend on SceneSprocketsBlinnPhong.

---

## 370: Public API surface is wider than intended and naming is uneven

+++
status: closed
priority: medium
kind: task
labels: effort:l, area:scenegraph, release
created: 2026-11-11T15:54:42Z
updated: 2026-11-12T04:27:02Z
closed: 2026-11-12T04:27:02Z
+++

Before the first release tag (#295), the public surface needs an audit. Several symbols look public by accident, and naming conventions differ between areas.

Probably public by accident:

- About 25 `Node...Component` structs in `NodeComponents.swift` (`NodeLabelComponent`, `NodeOpacityComponent`, ...), plus `SiblingIndexComponent`, `NodeReferenceComponent`, `SceneGraphMembershipComponent`.
- Global free functions with generic names: `distanceSquared(from:toOriginOf:)`, `cameraRelative(_:to:)`, `culledMeshEntries`, `meshEntriesInFrustum`, `sortedFrontToBack`, `renderBatches`, `materialDraw`, `groupedByVertexDescriptor`.
- A public extension on `simd_float4x4` in `ShaderMaterialTransforms.swift`.

Uneven naming:

- Namespacing: `SceneGraph.Node`, `SceneGraph.Action`, `SceneGraph.Fog`, `SceneGraph.Shape` are nested, but `Light`, `Camera`, `AudioPlayer` are top-level with no prefix.
- Three prefixes for top-level types: `SceneGraph...` (`SceneGraphShadows`, `SceneGraphPhysicsWorld`, `SceneGraphElement`), `Scene...` (`SceneAudio`, `SceneParticleSystem`, `SceneView`), and none.
- `GLTFSceneGraph` and `ModelIOSceneGraph` are load results that contain a scene graph. They are not scene graphs.
- `Light.LightType` repeats the outer name.
- Actions: `rotate(by:around:duration:)` and `rotate(to:duration:)`, next to `rotateBy(x:y:z:duration:)` and `rotateTo(x:y:z:duration:)`. `fadeIn` / `fadeOut` next to `fadeOpacity(to:)`.
- Angles: raw `Float` radians in `Light` (`innerConeAngle`, `outerConeAngle`) and actions, but an angle type in `PerspectiveProjection(verticalAngleOfView: .degrees(45))`.
- `SceneGraph.Shape`: `.box(width:height:length:)` uses `length` for depth, `.plane(width:height:)` and `.floor(width:length:)` name the same two axes differently.
- Queries return large unnamed tuples: `meshNodes(withMaterial:)` returns six fields, and `lightNodes`, `cameraNodes`, `shadowCasters` each return a different tuple.
- Two `hitTest(_ ray:)` overloads, one with `categoryBitMask:` and one with `options:` (which also contains `categoryBitMask`).
- `Node.isVisible`, `Node.isShown` and `Node.isActive` are three similar visibility-like flags.

Expected: every public symbol is public on purpose, and one naming convention applies across modules.

Related: #295, #106, #362.

- `2026-11-11T16:14:32Z`: Auto-fixer run: punted. Findings: (1) correction — the Node...Component structs are intentionally public: WorkingWithTheWorld.md documents them for ECS queries over SceneGraph.world (#269). Not accidental. (2) The free functions renderBatches, materialDraw and meshEntriesInFrustum are used by BlinnPhong/PBR/ShaderMaterial in other targets and are plausibly API for third-party SceneGraphMaterialRenderer authors; culledMeshEntries, sortedFrontToBack, groupedByVertexDescriptor, distanceSquared and cameraRelative have no users outside this package. (3) Every naming item (prefixes, nesting, GLTFSceneGraph/ModelIOSceneGraph, Light.LightType, rotateBy/rotateTo, angle types, Shape axis names, tuple returns, hitTest overloads, isVisible/isShown/isActive) is a rename of public API. Unblocker: answer 370-Q1 and 370-Q2.
- `2026-11-11T16:14:32Z`: Question 1 (decision): Renderer helpers: are renderBatches, materialDraw and meshEntriesInFrustum supported API for third-party material renderers (keep public, document), and should culledMeshEntries, sortedFrontToBack, groupedByVertexDescriptor, distanceSquared and cameraRelative become 'package' (still usable by sibling targets, hidden from clients)?
- `2026-11-11T16:14:33Z`: Question 2 (design): Naming convention to apply across modules: (a) nest everything under SceneGraph (SceneGraph.Light, SceneGraph.Camera, SceneGraph.Shadows, SceneGraph.Audio, SceneGraph.ParticleSystem, SceneGraph.PhysicsWorld), or (b) top-level types with one prefix 'Scene' (SceneLight, SceneCamera, SceneShadows ...), or (c) top-level, no prefix except where it clashes? Plus: rename GLTFSceneGraph/ModelIOSceneGraph to ...Import (or merge per #371), Light.LightType -> Light.Kind, rotateBy(x:y:z:) -> rotate(byEuler:), and angles as Angle in public API?
- `2026-11-12T02:15:28Z`: Answer 1: yes
- `2026-11-12T02:15:54Z`: Answer 2: c
- `2026-11-12T03:34:06Z`: Question 3 (decision): Applying 370-Q2 (c) literally renames ~20 prefixed types to generic top-level names: SceneArchive->Archive, SceneArchiveContext->ArchiveContext, SceneArchiveError->ArchiveError, SceneAudio->Audio, SceneCameraControl->CameraControl, SceneGraphShadows->Shadows, SceneViewport->Viewport, SceneGraphRenderContext->RenderContext, SceneGraphMaterialRenderer->MaterialRenderer, SceneGraphBackgroundRenderer->BackgroundRenderer, SceneGraphPrePassRenderer->PrePassRenderer, SceneGraphDebugMode->DebugMode, SceneGraphMaterialChannel->MaterialChannel, SceneGraphMembershipComponent->MembershipComponent, SceneViewDelegate->ViewDelegate, SceneViewManipulator->ViewManipulator (~700 uses). These clash and keep their prefix: SceneView (SwiftUI.View), SceneGraphElement (MetalSprockets.Element), SceneGraphPhysicsWorld (SwiftJolt), SceneGraphShadowMap (AddOns), SceneMaterial (SwiftGLTF), SceneParticleSystem (MetalSprocketsParticles). The generic names land in every importing app. Do all of these renames, only some (which?), or instead unify on one prefix (e.g. Scene… for all, dropping the SceneGraph… variants)?
- `2026-11-12T03:34:07Z`: Done: part 1 helpers to package + public ones documented (76e8fd28); part 2 Light.LightType -> Light.Kind (a8ef30ac); part 3 rotate(byEuler:)/rotate(toEuler:) (82609f65); GLTFSceneGraph/ModelIOSceneGraph were made internal by #371. Remaining: the type-prefix sweep, see 370-Q3. Not done either: the other naming items in the description (Shape axis names, tuple returns of meshNodes/lightNodes, isVisible/isShown/isActive, Float radians vs Angle) — they were not covered by 370-Q1/Q2.
- `2026-11-12T04:13:11Z`: Answer 3: do all
- `2026-11-12T04:27:03Z`: Per 370-Q3 (do all): 16 prefixed types renamed to plain names with deprecated aliases; clashing names keep their prefix. Earlier parts: 76e8fd28, a8ef30ac, 82609f65; #371 for the importers. Description items not covered by the answers (Shape axis names, meshNodes/lightNodes tuples, isVisible/isShown/isActive, Angle vs Float) are left as they are.

---

## 371: Model loading has three entry points with different result shapes

+++
status: closed
priority: low
kind: enhancement
labels: effort:m, area:assets
created: 2026-11-11T15:54:43Z
updated: 2026-11-12T03:30:20Z
closed: 2026-11-12T03:30:20Z
+++

There are three public ways to load a model file, and each returns something different.

- `ModelFile.load(_:)` returns a tuple `(node: SceneGraph.Node, warnings: [String])`.
- `ModelIOSceneGraph(url:materials:)` is a struct with `sceneGraph`, one optional `animation`, and `warnings`.
- `GLTFSceneGraph` is a struct with `sceneGraph`, an `animations` array, `nodes`, `variantNames`, and `warnings`.
- `ModelFileLoader` is a fourth type, for archives.

What is wrong:

- A caller must know the file format to choose the entry point, or use `ModelFile.load` and lose the animations.
- One returns a node, two return a whole `SceneGraph`. Adding a loaded model to an existing scene needs different code for each.
- `animation` (optional, single) and `animations` (array) describe the same thing.
- Warnings are plain strings in all three, but in different containers.
- The type names say "SceneGraph", but the types are load results.

Expected: one obvious way to load a model file, with one result shape whatever the format.

Related: #358, #31.

- `2026-11-11T16:15:14Z`: Question 1 (design): Proposed: one entry point, 'ModelFile.load(_ url:) throws -> ModelFile.Result' where Result is a struct { node: SceneGraph.Node (root named after the file, detached), animations: [SceneGraph.AnimationClip], warnings: [String] } for every format (glTF variants exposed as an optional 'variants' field). GLTFSceneGraph and ModelIOSceneGraph become internal (or renamed GLTFImport/ModelIOImport and kept for format-specific options), and ModelIOSceneGraph's single 'animation' becomes 'animations'. Callers that want a whole SceneGraph wrap the node. Approve or amend?
- `2026-11-11T16:15:15Z`: Auto-fixer run: punted. Unifying the loaders changes or removes public types (GLTFSceneGraph, ModelIOSceneGraph, ModelFile.load's tuple); users: Composer EditorModel, KeynoteDemo, BurningFox. Unblocker: answer 371-Q1. Related naming question: 370-Q2.
- `2026-11-12T02:16:05Z`: Answer 1: approve
- `2026-11-12T03:30:21Z`: Per 371-Q1: ModelFile.load (URL, GLTFAsset or MDLAsset) returns ModelFile.Result {node, animations, warnings, variants, environmentMap}; GLTFSceneGraph/ModelIOSceneGraph are internal (GLTFImport/ModelIOImport); Model I/O animations are an array. environmentMap added beyond the approved list so glTF image-based light is not lost.

---

## 372: Node's local transform is exposed through four overlapping properties

+++
status: closed
priority: medium
kind: enhancement
labels: area:scenegraph, effort:m
created: 2026-11-11T16:33:13Z
updated: 2026-11-12T00:09:14Z
closed: 2026-11-12T00:09:14Z
+++

A node's local transform can be read and written four ways, each with its own type:

- `localTransform: SceneGraph.LocalTransform`, an enum of `.matrix(simd_float4x4)` or `.trs(Transform3D)`
- `transform: float4x4`
- `trs: Transform3D` (GeometryLite3D)
- `eulerAngles: Euler`, which reads and writes only the rotation

The world-space side adds `worldTransform`, `worldPosition` and `worldOrientation`. There is no local `position`, so the most common edit is `node.trs.translation = ...` (98 times in the repository).

What is wrong:

- Four properties describe one value. A reader must know that they alias each other, and which one keeps data: setting `transform` on a TRS node turns it into a matrix node, and reading `trs` from a matrix node decomposes the matrix.
- `LocalTransform` is the real storage type, but it is the least used. Most call sites go through `trs` or `transform`.
- There is no single value that can be passed around, stored or animated while still offering the matrix, TRS, Euler and position views of it.
- Across the MetalSprockets packages, transform-like types are separate and unrelated: `SceneGraph.LocalTransform` (SceneSprockets), `Transform3D` (GeometryLite3D), `Transforms` and `ViewTransforms` (MetalSprocketsAddOns), `ShaderMaterialTransforms` (SceneSprocketsShaders), and a private `Transform` in MetalSprocketsGLTF animation.

Expected: one transform type on Node that is the single source of truth, from which the matrix, translation/rotation/scale, Euler angles and position can all be read and written.

Related: #367 (node construction verbosity, the proposed `position` property), #370 (public API naming).

- `2026-11-11T22:48:47Z`: The `trs` name itself is part of the problem. With GeometryLite3D 0.3, `Transform3D` can store a matrix or components, so `Node.trs: Transform3D` and `Node.transform: float4x4` now describe the same value and only differ in type; `trs` mirrors `transform`. `trs` is also an abbreviation, and the enum case `LocalTransform.trs` repeats it. Expected: no property named `trs`; one transform property on Node.
- `2026-11-12T00:09:15Z`: Node.transform: Transform3D is the single stored local transform. trs, localTransform, eulerAngles, the float4x4 transform property and SceneGraph.LocalTransform are removed; parts are read and written through transform (translation, rotation .quaternion/.euler, scale, matrix). Archive format unchanged.

---

## 373: Node.shape can disagree with the mesh in Node.content

+++
status: closed
priority: medium
kind: bug
labels: area:scenegraph, effort:s
created: 2026-11-11T16:35:41Z
updated: 2026-11-12T01:36:26Z
closed: 2026-11-12T01:36:26Z
+++

`SceneGraph.Node.shape` is stored separately (`shapeStorage`) from the mesh in `content`. Setting `shape` rebuilds `content`, but setting `content` does not touch `shapeStorage`.

Repro (from reading the code, not run):
1. `let node = SceneGraph.Node(shape: .sphere(radius: 1), material: material)`
2. `node.content = .mesh(otherMesh, material: material)` (or `.light(...)`, `.empty`)
3. Read `node.shape`.

Expected: `nil` (the node no longer shows a shape), or a shape that matches the mesh.
Actual: `.sphere(radius: 1)`. The node reports a shape that it does not draw. Archives and inspectors that read `shape` then describe the wrong geometry.

Code: `Sources/SceneSprockets/Shape.swift` (`shape` getter/setter), `Node+Fields.swift` (`content` setter).

Related: #372 (other overlapping Node properties).

- `2026-11-12T01:36:27Z`: Node remembers the mesh its shape built (and that mesh subdivided); shape returns nil once content shows any other mesh or non-mesh content. Materials, shadow flags and subdivision keep the shape. Test shapeFollowsContent.

---

## 374: ShaderMaterial.isTransparent does not read back what was set

+++
status: closed
priority: low
kind: bug
labels: area:renderer, effort:s
created: 2026-11-11T16:35:41Z
updated: 2026-11-12T01:38:21Z
closed: 2026-11-12T01:38:21Z
+++

`ShaderMaterial.isTransparent` is a settable property, but its getter is `alphaBlends || renderState.blendsWithBackground`, and the setter writes only `alphaBlends`.

Repro:
1. `var material = ShaderMaterial(..., renderState: MaterialRenderState(blendMode: .add))`
2. `material.isTransparent = false`
3. Read `material.isTransparent`.

Expected: `false`, or the property is read-only.
Actual: `true`. The value is derived from two sources and only one is settable through this property.

Blinn-Phong's `isTransparent` is read-only and derived (`opacity < 1 || usesDiffuseTextureAlpha || renderState.blendsWithBackground`), so the two material families behave differently.

Code: `Sources/SceneSprocketsShaderMaterial/ShaderMaterial.swift`.

- `2026-11-12T01:38:21Z`: isTransparent is now read-only (usesAlphaBlending || renderState.blendsWithBackground), like Blinn-Phong. The setting it wrote is the public stored usesAlphaBlending, which reads back; init parameter renamed to match. Archive key unchanged.

---

## 375: PBRSceneMaterial is a value type that shares mutable state between copies

+++
status: closed
priority: medium
kind: bug
labels: area:renderer, effort:m
created: 2026-11-11T16:35:42Z
updated: 2026-11-12T02:22:44Z
closed: 2026-11-12T02:22:44Z
+++

`PBRSceneMaterial` is a struct, but it wraps a `PBRMaterial` class and `renderState` writes through to it (`nonmutating set { pbrMaterial.renderState = newValue }`).

Repro:
1. `let a = try PBRSceneMaterial(baseColor: [1, 0, 0, 1])`
2. `var b = a`
3. `b.renderState.blendMode = .add`
4. Read `a.renderState.blendMode`.

Expected: `.alpha`. Changing a copy of a value type does not change the original.
Actual: `.add`. Every copy that wraps the same `PBRMaterial` changes. The doc comment on `renderState` says so.

Also, the material's alpha and blending are described in two places: `pbrMaterial.uniforms.alphaMode` (opaque, mask, blend) and `renderState.blendMode`. `isTransparent` reads `pbrMaterial.isBlended`, not `renderState`.

Code: `Sources/SceneSprocketsPBR/PBRSceneGraph.swift`.

Related: #368 (material API consistency).

- `2026-11-12T01:36:44Z`: Question 1 (design): PBRSceneMaterial exposes 'public var pbrMaterial: PBRMaterial' (a class), so any copy can mutate shared state through it, not only through renderState. Fix by (a) copy-on-write: make pbrMaterial internal, expose value properties (uniforms, renderState, doubleSided, textureTransforms) with mutating setters that copy the PBRMaterial when not uniquely referenced (copying allocates a GPU buffer, so a failed copy would have to trap or keep sharing); or (b) make PBRSceneMaterial a final class, so sharing is explicit, like SCNMaterial? Option (b) also changes BlinnPhongSceneMaterial/ShaderMaterial consistency (#368). Which one?
- `2026-11-12T01:36:45Z`: Auto-fixer run: punted. The shared state is reachable through the public pbrMaterial class reference, not only renderState, so a real fix is either copy-on-write with pbrMaterial hidden, or making the type a class. That is an API decision (it also touches #368). Unblocker: answer 375-Q1.
- `2026-11-12T02:16:33Z`: Answer 1: b
- `2026-11-12T02:22:44Z`: Per 375-Q1 (b): PBRSceneMaterial is now a final class, so sharing is explicit (like SCNMaterial); renderState has a normal setter. Test pbrSceneMaterialHasReferenceSemantics.

---

## 376: Hit-test category mask is passed several different ways

+++
status: closed
priority: low
kind: enhancement
labels: area:scenegraph, effort:s
depends: 369
created: 2026-11-11T16:35:42Z
updated: 2026-11-12T03:10:43Z
closed: 2026-11-12T03:10:43Z
+++

The node category filter for hit testing reaches the hit test through several paths:

- `SceneGraph.hitTest(_ ray:, categoryBitMask:)` takes it as a parameter.
- `SceneGraph.hitTest(_ ray:, options:)` and `hitTest(segmentFrom:to:options:)` take it inside `HitTestOptions.categoryBitMask`.
- `SceneView(hitTestCategoryBitMask:)` takes another mask, and SceneView combines it with the active camera's `Camera.categoryBitMask` before calling `hitTest`.

What is wrong:

- Two `hitTest(_ ray:...)` overloads express the same filter differently. A caller with options and a mask must choose which one wins.
- In SceneView the effective filter is `camera.categoryBitMask & hitTestCategoryBitMask`, which a caller can only learn from the code or the doc comment.

Expected: one way to give a hit test its category filter.

Related: #370 (public API naming), #369 (SceneView configuration).

- `2026-11-12T01:42:26Z`: SceneGraph part done: hitTest(_:categoryBitMask:) removed, the mask lives only in HitTestOptions. Remaining: SceneView's hitTestCategoryBitMask (combined with the camera mask). That parameter's fate belongs to the SceneView configuration redesign, so this now depends on #369.
- `2026-11-12T03:10:43Z`: SceneView part done: .sceneHitTestOptions(_:) takes the same SceneGraph.HitTestOptions as hitTest(_:options:), so the category mask has one home everywhere; the camera's mask narrows it for taps (documented, tested). Replaces sceneHitTestCategoryBitMask.

---

## 377: Back-face culling is configured differently for each material family

+++
status: closed
priority: low
kind: enhancement
labels: area:renderer, effort:m
created: 2026-11-11T16:35:43Z
updated: 2026-11-12T02:29:01Z
closed: 2026-11-12T02:29:01Z
+++

Whether a material draws back faces is set in a different place for each family:

- Blinn-Phong: `BlinnPhongSceneMaterial.cullMode: MTLCullMode`, a field next to (not inside) `renderState`.
- PBR: `pbrMaterial.doubleSided` on the wrapped MetalSprocketsPBR material.
- ShaderMaterial: no setting; it draws with no culling.
- `MaterialRenderState`, the shared per-material draw state, has blend mode, depth read/write, color write mask and fill mode, but no culling.

What is wrong:

- The same visual property needs different code for each material type, and one type cannot express it at all.
- Code that works across materials (inspectors, archives, the transparent back-faces-first pass from #120) must know each family's field.

Expected: one culling setting that every material family honors, in the same place.

Related: #368 (material API consistency).

- `2026-11-12T01:42:41Z`: Question 1 (design): Where should culling live? Proposal: add 'cullMode: MTLCullMode = .back' (or a 'isDoubleSided: Bool') to MaterialRenderState, used by Blinn-Phong (replacing BlinnPhongSceneMaterial.cullMode) and ShaderMaterial (which gains culling). PBR keeps glTF's doubleSided on PBRMaterial, since PBRSceneMaterial uses MetalSprocketsPBR's own PBRRenderState, not MaterialRenderState; unifying that means either a MetalSprocketsPBR change or mapping PBRSceneMaterial onto MaterialRenderState (#375/#368). Two choices: (1) cullMode enum vs isDoubleSided bool, and default back vs none (Blinn-Phong defaults to none today); (2) leave PBR on doubleSided, or also move PBR?
- `2026-11-12T01:42:41Z`: Auto-fixer run: punted. Unifying culling means choosing the shared setting's shape and default, and PBR's render state is a separate MetalSprocketsPBR type, so it touches #375/#368 too. Unblocker: answer 377-Q1.
- `2026-11-12T02:16:44Z`: Answer 1: thats good
- `2026-11-12T02:29:01Z`: Per 377-Q1: MaterialRenderState.cullMode (default .none) is the culling setting for Blinn-Phong and ShaderMaterial; BlinnPhongSceneMaterial.cullMode removed; ShaderMaterial now culls (mirror-aware); PBR keeps doubleSided. Old Blinn-Phong archives (top-level cullMode) still load.

---

## 378: SceneSprockets does not build against GeometryLite3D's new Transform3D

+++
status: closed
priority: medium
kind: task
labels: area:scenegraph, effort:m, upstream
created: 2026-11-11T19:19:47Z
updated: 2026-11-11T22:49:22Z
closed: 2026-11-11T22:49:22Z
+++

GeometryLite3D main (local, not yet pushed or tagged; SceneSprockets pins upToNextMinor from 0.2.7) changed `Transform3D`:

- `rotation` is now `Rotation3D` (`.euler(Euler)` or `.quaternion(simd_quatf)`), not `simd_quatf`.
- Storage is `.matrix(float4x4)` or `.components(translation:rotation:scale:)`.

Building SceneSprockets against it (throwaway copy with a local path dependency) fails in the SceneSprockets target:

- `NodeSpace.swift`: `worldOrientation` and `eulerAngles` read and assign `simd_quatf` through `trs.rotation` / `Transform3D.rotation`.
- `Constraint.swift` (lines 174, 188, 199, 209, 247, 305, 306): assigns `simd_quatf` to `rotation`, multiplies `Rotation3D * simd_quatf`, calls `.inverse` on `Rotation3D`.

The build stopped at that target. There are about 88 `.rotation` uses in 38 files across Sources, Tests, Examples and SceneSprocketsComposer, so later targets (Gizmos, Physics, PBR glue, tests, demos, tutorials such as `node.trs.rotation = simd_quatf(...)`) are likely to break as well. MetalSprocketsGLTF, MetalSprocketsPBR, MetalSprocketsAddOns, Interaction3D and SwiftMesh compiled against it.

The new `Transform3D` also overlaps with `SceneGraph.LocalTransform` (matrix or TRS), which is the subject of #372.

Upstream review issues: GeometryLite3D #49–#55.

- `2026-11-11T22:49:22Z`: Ported to GeometryLite3D 0.3.0 (and SwiftMesh 0.1.0, MetalSprockets 0.2.10, PBR 0.1.1, GLTF 0.0.4, Interaction3D 0.2.1, Particles 0.0.3, AddOns 0.2.6). Demo package still blocked on SceneSprocketsAddOns #1.

---

## 379: visionOS immersive: SceneSprockets shaders cannot render stereo

+++
status: closed
priority: medium
kind: feature
labels: effort:m, area:renderer
depends: 380
created: 2026-11-12T19:17:28Z
updated: 2026-11-12T19:46:22Z
closed: 2026-11-12T19:46:22Z
+++

SceneSprockets' own vertex shaders take one camera and ignore [[amplification_id]]: BlinnPhong, DebugView, Deformation, ShaderMaterialSamples, ShadowCasters, SkyGradient. Their pipelines do not set maxVertexAmplificationCount. Both eyes cannot be drawn in one pass.

Dependencies with the same gap: MetalSprocketsAddOns (most shaders, see its issue tracker) and MetalSprocketsParticles #98. MetalSprocketsPBR and GaussianSplats already support stereo.

- `2026-11-12T19:40:04Z`: #380 landed: renderers read context.stereoViews / viewCount / viewProjections (and StereoViews.relativeViewProjections for camera-relative ones like Blinn-Phong and PBR), call stereoViews.configure(encoder) per draw, and set maxVertexAmplificationCount. SceneSprocketsPBR can map StereoViews to PBRStereoViews.
- `2026-11-12T19:46:22Z`: Stereo via vertex amplification for Blinn-Phong (single + instanced), ShaderMaterial (new per-view ShaderMaterialTransforms fields, appended so old layouts still work; samples use them), DebugView, SkyGradient, PBR (maps StereoViews to PBRStereoViews; no transmission pre-pass in stereo, PBR uses coverage) and SceneText. Each is tested: stereo slices match per-eye mono renders. Not covered here: particles (MetalSprocketsParticles #98) and AddOns-drawn decorations/gizmos/outlines (MetalSprocketsAddOns #113) still draw one view; screen-space passes are #382. Custom ShaderMaterial shaders that ignore [[amplification_id]] draw eye 0 into both slices.

---

## 380: visionOS immersive: scene renderer has a single camera, no per-eye views

+++
status: closed
priority: medium
kind: feature
labels: effort:l, area:renderer
created: 2026-11-12T19:17:29Z
updated: 2026-11-12T19:40:03Z
closed: 2026-11-12T19:40:03Z
+++

The scene renderer carries one view and projection matrix. Immersive rendering needs 1–2 views (view matrix, projection, viewport per eye) passed to every material renderer, plus the amplification and viewport setup on each draw. MetalSprocketsPBR's PBRStereoViews already does this for PBR only; nothing shared exists for other renderers.

- `2026-11-12T19:40:04Z`: Added StereoViews (per-view view/projection/viewport, amplification setup, camera-relative view-projections) and SceneGraphElement(stereoViews:). RenderContext carries stereoViews, viewCount and viewProjections; viewMatrix/cameraMatrix become a center camera. SceneText draws stereo already. Other renderers still draw one view: #379.

---

## 381: visionOS immersive: no way to show a SceneSprockets scene in an ImmersiveSpace

+++
status: closed
priority: medium
kind: feature
labels: effort:m, area:renderer
depends: 379, 380
created: 2026-11-12T19:17:29Z
updated: 2026-11-12T20:08:06Z
closed: 2026-11-12T20:08:06Z
+++

There is no immersive entry point that takes a SceneSprockets scene and renders it with MetalSprockets' ImmersiveRenderContent / CompositorServices (head tracking, per-eye matrices, layered drawable). GLTF (GLTFImmersiveSpace), GaussianSplats (SplatImmersiveContent) and PBR (PBRImmersiveScene) have equivalents.

- `2026-11-12T20:08:06Z`: Added SceneImmersiveElement (visionOS): draws a scene graph inside ImmersiveRenderContent with StereoViews from the ImmersiveContext, the scene pass as the compositor's ImmersiveRenderPass (progressive stencil), pre-passes detached from the compositor context, sceneTransform placement, and per-frame actions/particles/constraints. Stereo frames skip shadow, fog, AO and color passes (#382). Compiles for visionOS device; not run on a device or simulator (MetalSprockets' immersive runtime encodes nothing in the simulator). No demo yet: the SceneSprocketsDemo visionOS build fails at CodeSign of SceneSprocketsDemoSupport's resource bundle, unrelated to this change; the visionOS simulator build fails in MetalSupport (MTLGPUFamily.metal4 missing in the xrsimulator SDK).

---

## 382: visionOS immersive: screen-space passes assume a single 2D target

+++
status: open
priority: low
kind: feature
labels: effort:m, area:renderer, umbrella
milestone: Rendering
depends: 380
created: 2026-11-12T19:17:30Z
updated: 2026-11-23T03:12:53Z
+++

Screen-space passes are skipped in stereo (visionOS immersive). SceneGraphElement drops the post targets whenever stereoViews is set, so for both eyes there is no shadow mask (renderers that rely on it lose shadows), ambient occlusion, fog, color adjust, auto exposure or soft particles. SelectionOutline (JumpFlood/SilhouetteMask) has no stereo path.

Each pass needs texture2d_array targets (one slice per eye) and a per-eye view-projection for depth reconstruction. This is testable on macOS with layered offscreen targets, as StereoRenderTests do.

Decided (2026-11-23):
- Split into one subtask per pass under this issue? Decision: yes.
- Which pass first? Decision: shadow mask, then fog.

- `2026-11-23T03:12:53Z`: Split into #634 (shadow mask, first), #635 (fog), #636 (ambient occlusion), #637 (color adjust, auto exposure), #638 (soft particles), #639 (selection outline).

---

## 383: visionOS immersive: culling and transparency sorting use one camera

+++
status: closed
priority: low
kind: feature
labels: effort:s, area:renderer, subtask, bounds
milestone: VisionOS
depends: 380
created: 2026-11-12T19:17:30Z
updated: 2026-11-22T16:30:22Z
closed: 2026-11-22T16:30:22Z
+++

Frustum culling and back-to-front transparency sorting are computed from a single camera. In stereo, objects visible to only one eye could be culled, and sort order should be consistent across both eyes.

- `2026-11-22T16:30:22Z`: meshEntriesInFrustum takes stereoViews: an entry is visible if any view's frustum holds it (camera-relative to the center). Blinn-Phong passes context.stereoViews; PBR already tested every view. Transparency sorting uses the center camera, so both eyes draw in one order.

---

## 384: Own StereoViews duplicates other packages' stereo view types

+++
status: closed
priority: medium
kind: enhancement
labels: effort:s
created: 2026-11-12T20:42:21Z
updated: 2026-11-12T21:04:00Z
closed: 2026-11-12T21:04:00Z
+++

StereoViews is this package's own copy of per-view stereo matrices, viewports and vertex amplification setup. MetalSprocketsAddOns, MetalSprocketsPBR, MetalSprocketsParticles and SceneSprockets each have one, and callers convert between them at every boundary. See MetalSprockets #MetalSprockets#558.

## Proposed fix (per schwa)

Once MetalSprockets ships a shared StereoViews (#MetalSprockets#558) in a tagged release, adopt it in place of StereoViews and bump the MetalSprockets dependency.

- `2026-11-12T20:42:25Z`: Also: SceneSprockets.StereoViews collides with MetalSprocketsAddOns.StereoViews (0.2.7), so files importing both get 'StereoViews is ambiguous'. Resolving this needs the MetalSprockets, AddOns (#MetalSprocketsAddOns#126), PBR (#MetalSprocketsPBR#25) and Particles (#MetalSprocketsParticles#245) releases, then removing the PBRStereoViews/ParticleStereoViews conversions in PBRSceneGraph and SceneGraphRenderer.
- `2026-11-12T21:04:00Z`: Adopted the shared MetalSprockets StereoViews (0.2.11); removed SceneSprockets.StereoViews and the PBR/Particles conversions. AddOns, PBR and Particles are pinned to main until they are tagged.

---

## 385: Demo has no way to view a scene in a visionOS immersive space

+++
status: closed
priority: medium
kind: feature
labels: area:demo, effort:m
milestone: Demo
depends: 386
created: 2026-11-12T21:05:10Z
updated: 2026-12-08T19:22:08Z
closed: 2026-12-08T19:22:08Z
+++

The demo's visionOS immersive space (SceneImmersiveElement, #381) has never run on a device. The immersive space and toolbar toggle exist, and the window-edits-while-immersive crash is fixed (#386).

The visionOS build from GitHub fails to codesign: SceneSprocketsAddOns_SceneSprocketsTerrain.bundle has a top-level Resources folder. The fix (renamed to Heightmaps) is SceneSprocketsAddOns 0f5cd695, committed but not pushed; with local packages (MetalSprockets Workspaces/SceneSprocketsDemo.xcworkspace) the demo builds for visionOS.

To do:
- Verify on a Vision Pro: the immersive space opens and renders, and the window (keynote slides) works while immersive without a crash.
- Push SceneSprocketsAddOns 0f5cd695 and update the resolved version here.

Related: #392 (particle crash seen in a session that used the immersive space).

- `2026-11-23T02:52:20Z`: Question 1 (verify): On a Vision Pro: does the demo's immersive space open and render, and do the keynote slides keep working in the window while immersive? Recommended: Run it and report yes/no
- `2026-11-23T02:52:20Z`: Question 2 (decision): May I push SceneSprocketsAddOns 0f5cd695 (Terrain bundle Resources→Heightmaps codesign fix) and update the resolved version here? Recommended: Yes
- `2026-11-23T13:33:52Z`: Answer 1: I will test
- `2026-11-23T13:33:59Z`: Answer 2: Yes
- `2026-11-23T13:40:38Z`: SceneSprocketsAddOns 0f5cd695 (Terrain bundle codesign fix) pushed to main; the demo package now resolves it. Waiting on the on-device check (Q1).
- `2026-12-08T19:22:08Z`: Moved to SceneSprocketsPresentation#1 with the demo app.

---

## 386: Scene graph cannot be rendered from a thread other than the one that edits it

+++
status: closed
priority: high
kind: bug
labels: area:renderer, effort:xl, has-subtasks
depends: 387, 388, 389, 390, 391
created: 2026-11-12T21:24:45Z
updated: 2026-11-12T21:46:10Z
closed: 2026-11-12T21:46:10Z
+++

The visionOS immersive render loop (MetalSprockets ImmersiveRuntime) builds frames off the main thread. SceneImmersiveElement traverses the scene graph there while the app edits it on the main thread. Node data lives in a SwiftECS World, which has no synchronization, so this is a data race.

Steps to reproduce (visionOS device):
1. Run SceneSprocketsDemo, open the keynote demo.
2. Open the immersive space (toolbar Immersive button, uncommitted work for #385).
3. Advance a slide with the toolbar.

Actual: crash, 'Swift runtime failure: Index out of range' in ComponentRef.untrackedValue via SceneGraph.Node.readField (Node+Entity.swift:306), reached from SceneGraph.advanceParticles -> visitActive -> Node.transform on the render thread, while the main thread runs KeynoteDemo.breakIntroTitles() creating nodes.

Expected: the app can edit the scene graph on its own thread while another thread renders it.

Renderers read live nodes throughout frame building (MeshEntry.node, level of detail, deformation, particles, text), and the World can also be written directly by an ECS app (#269), so no single place guards the reads.

## Proposed fix (per schwa)

A presentation snapshot, like SceneKit's presentation tree: once per frame, on the thread that owns the scene graph, copy what rendering needs (mesh entries with their values, lights, cameras, particles, text, environment, revisions) into an immutable snapshot. Renderers read only the snapshot, so the render thread takes no locks and never touches live nodes. Reuse unchanged parts across frames using revision.structure and revision.transform. A per-graph lock was considered and rejected: it adds a lock to every field access on both threads and blocks one thread on the other.

- `2026-11-12T21:25:35Z`: Split into subtasks, in order: #387, #388, #389, #390, #391.
- `2026-11-12T21:46:10Z`: Fixed by #387-#391: renderers draw an immutable SceneGraph.Presentation; ScenePresenter publishes snapshots from the main actor for off-main renderers. Known limits: materials and meshes are shared references, so mutating a material's properties while another thread renders is still racy; apps poking SceneParticleSystem.runtime() directly must do so on the rendering thread.

---

## 387: No immutable per-frame snapshot of what rendering reads from a scene graph

+++
status: closed
priority: high
kind: task
labels: area:renderer, effort:m, subtask
created: 2026-11-12T21:25:34Z
updated: 2026-11-12T21:27:40Z
closed: 2026-11-12T21:27:40Z
+++

There is no SceneGraph.Presentation: an immutable copy, built once per frame on the owning thread, of mesh entries with their values, lights, cameras, environment, fog and post-processing, particles, text and revisions, reusing unchanged parts by revision.structure and revision.transform. Done when: tests show a snapshot matches the live graph and unchanged parts are reused. Part of #386.

- `2026-11-12T21:27:40Z`: Added SceneGraph.Presentation and presentation(): mesh entries (now carrying nodeID, categoryBitMask, renderingOrder, meshBounds, levelsOfDetail), lights with lightCategoryBitMask, cameras, texts, particle systems, environment, fog, post-processing and bounds; revision-dependent parts cached by revision. Node text and particle-system lists now bump revision.structure. Not yet used by rendering (#388).

---

## 388: SceneGraphElement walks the live scene graph while building a frame

+++
status: closed
priority: high
kind: task
labels: area:renderer, effort:m, subtask
depends: 387
created: 2026-11-12T21:25:34Z
updated: 2026-11-12T21:32:38Z
closed: 2026-11-12T21:32:38Z
+++

SceneGraphElement and its shared steps (culling, level of detail, batching, shadows) read live nodes. Done when: it takes a snapshot, SceneView builds one per frame on the main thread, and the shared steps read only the snapshot. Part of #386.

- `2026-11-12T21:32:38Z`: SceneGraphElement now stores a Presentation (new init(presentation:cameraID:...); init(sceneGraph:) snapshots on the calling thread, which for SceneView is the main thread). Camera/light/context, LOD, culling, sorting, batching, text, particles list, fog, post-processing and shadow bounds read the snapshot. Remaining live-node reads are deformation/skin (GPUDeformation, shadow caster skinning) and the material renderers: #389. Test: an element built from a snapshot still draws a node removed from the graph afterwards.

---

## 389: Material renderers read live nodes through MeshEntry.node

+++
status: closed
priority: high
kind: task
labels: area:renderer, effort:m, subtask
depends: 388
created: 2026-11-12T21:25:34Z
updated: 2026-11-12T21:36:06Z
closed: 2026-11-12T21:36:06Z
+++

Blinn-Phong, PBR, ShaderMaterial, debug views and GPU deformation read entry.node while building elements. Done when: they read only snapshot values. Part of #386.

- `2026-11-12T21:36:06Z`: MeshEntry now copies skin pose (SkinPose: joint IDs, joint world transforms, inverse binds), skin vertices, morph targets and weights, plus a per-node NodeRenderCache that only rendering uses. Blinn-Phong batching, PBR layout/pose/primitives, GPU and CPU deformation and shadow-caster skinning read entries only. Breaking: PBRNodeLayout.jointNodes/skins became jointIDs/jointWorldTransforms/skins: [SkinPose]; Node.deformationCache/gpuDeformation moved to Node.renderCache. Test: a snapshot's skin pose and morph weights survive later edits.

---

## 390: Particles and node text are read from live nodes during rendering

+++
status: closed
priority: high
kind: task
labels: area:renderer, effort:s, subtask
depends: 388
created: 2026-11-12T21:25:35Z
updated: 2026-11-12T21:38:45Z
closed: 2026-11-12T21:38:45Z
+++

Particle simulation input (world transforms, visibility) and SceneText are gathered from live nodes at render time. Done when: both come from the snapshot. Part of #386.

- `2026-11-12T21:38:45Z`: Particles: SceneParticleSystem split into an editing side (system, restart, advance) and a rendering side (runtime, time). presentation() drains each system's edits into a SceneParticleSystem.Frame (step, placement, hidden, description + generation, restart); SceneGraphElement simulates and draws from frames only. Text already came from the snapshot (#388); the old visibleTexts walk is gone. Caveat (documented): runtime() and time are rendering-side; apps that poke the runtime directly (BurningFox) are only safe when rendering on the editing thread. Test: edits travel in frames and the editing side never creates the runtime.

---

## 391: Immersive rendering cannot use a snapshot published by the main thread

+++
status: closed
priority: high
kind: task
labels: area:renderer, effort:m, subtask
depends: 389, 390
created: 2026-11-12T21:25:35Z
updated: 2026-11-12T21:46:09Z
closed: 2026-11-12T21:46:09Z
+++

SceneImmersiveElement advances and reads the live graph on the render thread. Done when: the main thread advances actions, particles and constraints and publishes snapshots, the immersive element renders the latest one, and a test edits the graph on one thread while another renders from snapshots. Part of #386.

- `2026-11-12T21:46:10Z`: Added ScenePresenter (main actor): steps update hook, actions, particles, constraints (with the viewer transform reported by the render side) and publishes presentation(); takePresentation() hands particle steps out once, peekPresentation() reads without taking. SceneImmersiveElement now takes a presenter and never touches the live graph; the demo uses one. Test: main actor edits and steps the graph while another thread renders snapshots. Under TSan: no scene graph races (control run rendering the live graph reproduces 'Index out of range' and ~20 scene graph races). Remaining TSan report is in MetalSprockets SubmissionCompletion (init vs Metal completion callback).

---

## 392: Crash (EXC_BAD_ACCESS) in ParticleSystemRuntime.planFrame while the window's SceneView simulates particles (visionOS demo)

+++
status: closed
priority: high
kind: bug
labels: area:renderer, crash, effort:m
milestone: Correctness
created: 2026-11-12T22:24:08Z
updated: 2026-11-20T06:32:00Z
closed: 2026-11-16T21:38:02Z
+++

Seen on Apple Vision Pro in SceneSprocketsDemo. Exact steps not recorded; the session used the immersive space (#385). Not yet known whether the immersive space was open, opening or closing at the time.

Actual: EXC_BAD_ACCESS (code=1, address=0x51e39e5388717e50) on the main thread, in a Swift release during particle frame planning:

  * thread #1, queue = 'com.apple.main-thread', stop reason = EXC_BAD_ACCESS (code=1, address=0x51e39e5388717e50)
    frame #0: libswiftCore.dylib`_swift_release_dealloc + 48
    frame #1: libswiftCore.dylib`swift::RefCounts<...>::doDecrementSlow<(swift::PerformDeinit)1>(...) + 168
    frame #2: SceneSprocketsDemo`merged outlined destroy of Swift.Optional<SwiftUI.Font.Design> + 48
    frame #3: SceneSprocketsDemo`ParticleSystemRuntime.planFrame(deltaTime:colliders:transforms:trackedObjects:) at <compiler-generated>:0 [opt]
    frame #4: SceneSprocketsDemo`ParticleSystemRuntime.simulate(deltaTime:colliders:transforms:trackedObjects:view:) at ParticleSystemRuntime.swift:585:24 [opt]
    frame #5: SceneSprocketsDemo`SceneParticleSystem.simulate(_:view:) at Particles.swift:140:28 [opt]
    frame #6: SceneSprocketsDemo`closure #10 in SceneGraphElement.body.getter at SceneGraphRenderer.swift:257:91 [opt]
    frame #8: SceneSprocketsDemo`SceneGraphElement.body.getter() at SceneGraphRenderer.swift:257:71 [opt]
    ...
    frame #88: SceneSprocketsDemo`closure #1 in RenderViewViewModel.draw(_:) at RenderView.swift:765:32 [opt]
    frame #92: MetalKit`-[MTKView draw] + 180
    frame #93: MetalKit`-[MTKViewDisplayLinkTarget draw] + 32

The caller is the window's SceneView (RenderView/MTKView display link, element tree SceneGraphElement + overlay + ManipulatorOverlayPass), not the immersive render loop. A freed object is released inside planFrame, which suggests memory corruption.

Possibly related (unverified): each SceneParticleSystem has one GPU ParticleSystemRuntime. With #391, the immersive render loop simulates it off the main thread. If the window's SceneView and the immersive space ever render the same scene at once (for example while the space opens or closes, or if the window is not blanked), two threads would drive the same runtime.

- `2026-11-16T19:43:27Z`: Related: #385 (demo immersive space).

---

## 393: SceneView does its per-frame CPU work on the main thread

+++
status: closed
priority: medium
kind: enhancement
labels: effort:l
created: 2026-11-14T21:32:01Z
updated: 2026-11-14T23:17:41Z
closed: 2026-11-14T23:17:41Z
+++

SceneView builds and encodes each frame on the main thread: advancing actions and particles, taking the presentation, culling, and encoding the scene, shadow and particle passes. In a busy scene this takes most of the main thread, so everything else on it waits: UI, input handling, and app logic in the delegate.

Seen in TinyTorii (TinyTorii #68): in first-person mode there is a noticeable lag between pressing a movement key and the camera moving. An offscreen frame of its sample town takes about 70 ms of CPU. The demo frame meter also shows CPU frame time well above GPU time in several demos (see the profiling notes in this file).

The scene graph already hands edits to a rendering side through presentation() and Frame (#390), which visionOS immersive spaces use to render on another thread. SceneView on macOS and iOS does not.

## Proposed fix (per user)

Move the per-frame work off the main thread, so the main thread only edits the scene graph and handles UI and input.

- `2026-11-14T21:36:45Z`: Blocked by MetalSprockets #560: RenderView on macOS and iOS can only render on the main thread (MTKView delegate), so SceneView has no way to encode frames elsewhere. The SceneSprockets side (ScenePresenter stepping on main, SceneGraphElement(presentation:) on the render thread) already exists. Note: user closures that build elements per frame (sceneOverlay, sceneDecorations, ViewManipulator.overlay) would then run off the main actor.

---

## 394: SceneView's per-frame element closures assume they run on the main actor

+++
status: closed
priority: medium
kind: task
labels: effort:m, area:ui
milestone: Correctness
depends: 393
created: 2026-11-14T21:37:01Z
updated: 2026-11-20T06:32:00Z
closed: 2026-11-16T21:52:47Z
+++

SceneView calls some closures every frame to build elements: sceneOverlay, sceneDecorations and ViewManipulator.overlay(viewport:). They run inside RenderView's content closure, which today is on the main thread, so callers read main-actor state (models, selection, gizmo state) from them freely.

If frame building moves off the main thread (#393, MetalSprockets #560), these closures run on the render thread. Their current signatures and callers do not account for that: reading main-actor or scene graph state from them would be a data race, and ViewManipulator is @MainActor-isolated.

- `2026-11-16T21:52:47Z`: No unit test: the change is to closure isolation (compile-checked) and docs. Frame building already calls these closures on the main actor in SceneView.step (#393); the returned elements in SceneSprocketsGizmos (TransformGizmo, SelectionOutline) capture values eagerly, so their bodies do not touch live state on the render thread.

---

## 395: SceneView on the render thread aborts: memoryless depth cannot be stored

+++
status: closed
priority: high
kind: bug
labels: effort:s
created: 2026-11-14T22:48:29Z
updated: 2026-11-14T22:48:32Z
closed: 2026-11-14T22:48:32Z
+++

With SceneView rendering on MetalSprockets' render thread (#393), the demo app aborts in Metal API validation:

    _MTLDebugValidateRenderPassDescriptorAndTrackAttachments:487: failed assertion `RenderPass Descriptor Validation
    Memoryless attachment content cannot be stored in memory.

Stack: MetalSprockets.RenderThread → RenderPass.workloadEnter → RecordingScope.beginRenderPass, while drawing SceneGraphElement.

SceneGraphElement's storesDepth comes from inputs that the main-thread step publishes, but the view's depth storage mode (memoryless unless there are post passes or an overlay) comes from SceneView's body. On the render thread the two can be from different updates, so the scene pass asks to store depth into a memoryless texture. MetalSprockets #571 describes a similar race inside RenderView.

---

## 396: Frame timing overlay is hidden under app chrome when SceneView ignores the safe area

+++
status: closed
priority: medium
kind: bug
labels: area:ui
created: 2026-11-14T23:29:43Z
updated: 2026-11-15T01:58:40Z
closed: 2026-11-15T01:58:40Z
+++

SceneView draws FrameTimingView in its own overlay at `.topTrailing` with a fixed `.padding()`. When the app makes SceneView ignore the safe area (so the scene draws under a translucent top bar) the overlay sits under the app's bar.

The app cannot work around this:
- The overlay position and padding are fixed and do not follow safe area insets.
- SceneView sets its own `onFrameTimingChange` callback inside, which replaces any callback the app sets outside, so the app cannot get the statistics to draw its own FrameTimingView.

## Repro
1. Put `SceneView(...).sceneFrameTiming(true).ignoresSafeArea()` in a ZStack with a top bar overlay.
2. Run.

Expected: the frame timing panel is visible below the bar, or the app can place it.
Actual: the top of the panel is under the bar.

Seen in TinyTorii (wander mode) with SceneSprockets 0.1.0.

---

## 397: No projected decals

+++
status: closed
priority: low
kind: feature
labels: effort:m, area:renderer
milestone: Rendering-2
created: 2026-11-16T20:03:49Z
updated: 2026-11-23T03:18:28Z
closed: 2026-11-23T03:18:28Z
+++

There is no way to project an image onto existing meshes, for example bullet holes, footprints or road markings. Moved from SceneSprocketsAddOns #24.

A decal draws its projector box, reads scene depth, rebuilds the world position, and blends the decal texture onto color. Scene depth is only readable after the scene pass, so decals need the second pass soft particles use, and post targets (off in stereo, #382, and with memoryless depth). Lit decals need surface normals (#510).

Decided (2026-11-23):
- API? Decision: a DecalMaterial on a box-mesh node (its transform is the projector box), drawn by a DecalRenderer after the scene pass; no new Content case.
- Are unlit decals (alpha and angle fade) enough at first? Decision: yes; lit and normal-map decals after #510.

---

## 398: No screen-space reflections

+++
status: blocked
priority: low
kind: feature
labels: effort:m, area:renderer
milestone: Rendering-2
created: 2026-11-16T20:03:49Z
updated: 2026-11-23T02:25:52Z
+++

Shiny surfaces reflect only the environment map. They do not reflect other objects in the scene. Moved from SceneSprocketsAddOns #25.

Blocked on #510: SSR traces reflected rays through the depth buffer and needs per-pixel normals and roughness, which the renderer does not produce. Without a temporal filter (#496) rough reflections are noisy.

---

## 399: No bloom, depth of field or motion blur

+++
status: closed
priority: low
kind: feature
labels: effort:m, area:renderer
milestone: Rendering-2
created: 2026-11-16T20:03:49Z
updated: 2026-11-23T02:28:07Z
closed: 2026-11-23T02:28:07Z
+++

Post-processing has no bloom, depth of field or motion blur. Moved from SceneSprocketsAddOns #26. Overlaps #45.

Every renderer tone-maps into the view's 8-bit target (#501), so a bloom pass would only see clipped color. Bloom needs the scene drawn linear into an rgba16Float target, a bright-pass and blur chain, then tone mapping and exposure as a final post pass. Motion blur also needs per-pixel velocity (#510).

Open questions:
- When bloom (or depth of field) is on, switch to that HDR path, with renderers skipping their own tone mapping? Proposed: yes; the default path stays as today.
- Merge this into #45 and split #45 into bloom, depth of field and motion blur? Proposed: yes.

- `2026-11-23T02:28:07Z`: Merged into #45, which now covers HDR, bloom, depth of field and motion blur with the decided HDR path.

---

## 400: No billboard imposters for distant meshes

+++
status: open
priority: low
kind: feature
labels: effort:m, area:renderer
milestone: Rendering-2
created: 2026-11-16T20:03:49Z
updated: 2026-11-23T02:11:50Z
+++

Distant meshes are drawn as full geometry or a lower LOD. They cannot be replaced by billboard imposters (pre-rendered views). Moved from SceneSprocketsAddOns #33. Related: #596 (billboards).

Pieces: a bake step that renders a node from N directions into an atlas with OffscreenRenderer; an impostor material that turns a quad toward the camera and picks the nearest atlas cell; and LevelOfDetail support, since a level today is only a mesh.

Open questions:
- Which kind first? Proposed: a ring of 8 views with baked color and alpha (fits trees and buildings); octahedral views with a normal atlas later.
- API? Proposed: LevelOfDetail(impostor:distance:), with Impostor.bake(node:views:size:) rendering the atlas once.

---

## 401: No GPU timing overlay per pass

+++
status: closed
priority: low
kind: feature
labels: effort:s, area:renderer
milestone: Rendering
created: 2026-11-16T20:03:49Z
updated: 2026-11-20T06:33:42Z
closed: 2026-11-20T06:33:42Z
+++

There is no overlay that shows how much GPU time each pass (shadows, the scene pass, post-processing, pre-passes) takes.

Moved from SceneSprocketsAddOns #38.

- `2026-11-20T06:33:42Z`: SceneGraphElement wraps its pass groups in gpuTimed: Shadow Casters, Pre-Passes, Scene, Shadow Mask, Ambient Occlusion, Fog, Color Adjust (SceneGPUTimingLabel). SceneView's sceneFrameTiming() overlay (FrameTimingView .all) lists them; apps can read them with onSceneFrameTimingChange / FrameTimingStatistics.gpuTimings.

---

## 402: Hit testing re-reads vertex positions on every call

+++
status: closed
priority: low
kind: enhancement
labels: area:scenegraph, effort:s
milestone: Performance
created: 2026-11-16T20:06:43Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-17T13:57:44Z
+++

SceneGraph.hitTest copies positions out of the vertex buffers on each call (and float2 UVs on each textureCoordinates call). The positions cache lives only for one call. Repeated hit tests, e.g. hover every frame, redo this work for static meshes. Related: #337.

- `2026-11-17T13:57:44Z`: Fixed. New HitTestGeometryCache keeps the positions and indices that hit tests read, keyed weakly by MTLBuffer, so repeated hit tests on static meshes read them once and entries go with their buffers. CPU-deformed meshes get new buffers each revision, so they get new entries. A buffer whose contents change in place keeps its old values. Test hitTestGeometryIsReadOnce checks one read per buffer and that entries go with the buffers (inside an autoreleasepool, since Metal buffers are autoreleased). UV reads (textureCoordinates) are not cached. Not measured.

---

## 403: Back-face culling in hit tests is wrong for odd triangles in strips

+++
status: closed
priority: low
kind: bug
labels: area:scenegraph, effort:s
milestone: Correctness
created: 2026-11-16T20:06:43Z
updated: 2026-11-20T06:32:00Z
closed: 2026-11-16T21:53:49Z
+++

In SceneGraph.hitTest, triangle strip triangle i uses indices (i, i+1, i+2) for every i. Odd triangles in a strip have reversed winding, so with HitTestOptions.backFaceCulling they are culled from the wrong side.

Expected: front faces of every strip triangle are hit.
Actual: odd strip triangles are hit only from their back side.

- `2026-11-16T20:08:31Z`: Related: #404 (both in triangle strip handling in SceneGraph.hitTest).

---

## 404: Hit testing ignores primitive restart in triangle strips

+++
status: closed
priority: low
kind: bug
labels: area:scenegraph, effort:s
milestone: Correctness
created: 2026-11-16T20:06:43Z
updated: 2026-11-20T06:32:00Z
closed: 2026-11-16T21:55:08Z
+++

SceneGraph.hitTest does not handle primitive restart indices (0xFFFF / 0xFFFFFFFF) in triangle strip submeshes. Triangles that span a restart are skipped only by the out-of-range index guard, not handled as strip breaks.

- `2026-11-16T20:08:32Z`: Related: #403.

---

## 405: Hit testing only reads float3 positions and float2 texture coordinates

+++
status: closed
priority: low
kind: enhancement
labels: area:scenegraph, effort:m
milestone: Physics-and-Scene
created: 2026-11-16T20:06:43Z
updated: 2026-11-22T16:14:54Z
closed: 2026-11-22T16:14:54Z
+++

MetalMesh.float3Values / float2Values return nil for any other format (half, packed, float4). Meshes with such positions give no hits; meshes with such UVs give nil from Hit.textureCoordinates. Line and point primitives are also never hit.

- `2026-11-22T16:14:54Z`: Hit testing and Hit.textureCoordinates read positions and texture coordinates in any float, half, or (normalized) integer vertex format. Line and point primitives split to #605.

---

## 406: No editor gizmos (grid, axes, light and camera icons, bounds)

+++
status: closed
priority: low
kind: feature
labels: effort:m, area:ui
milestone: Physics-and-Scene
created: 2026-11-16T20:13:10Z
updated: 2026-11-22T17:27:31Z
closed: 2026-11-22T17:27:31Z
+++

There is no ready-made set of editor aids: a ground grid, axes, icons for lights and cameras, and bounding boxes.

Moved from SceneSprocketsAddOns #35.

- `2026-11-22T17:27:31Z`: SceneSprocketsGizmos.EditorGizmos: grid, axes, light and camera icons (screen-size, drawn on top, pickable with hitTest), and world bounds of selected nodes; shapes(...) geometry and element(...) for sceneDecorations; grid, axes and bounds are depth-tested against the scene. The Composer's DebugShapes now delegates to it.

---

## 407: No path or spline nodes

+++
status: closed
priority: low
kind: feature
labels: effort:m, area:scenegraph
created: 2026-11-16T20:14:04Z
updated: 2026-11-22T17:19:47Z
closed: 2026-11-22T17:19:47Z
+++

There are no spline paths in the scene, and nothing that moves cameras or objects along a path.

Related: #81 (extruded Bézier path shape) could share the same spline type. Constraints (Constraint.swift) have no follow-path kind.

Moved from SceneSprocketsAddOns #36.

- `2026-11-22T17:19:47Z`: SceneGraph.Spline (Catmull-Rom through points, open or closed, arc-length t, position/tangent/length/reversed, Codable) and Action.follow(_:duration:orientsToPath:) (even speed, faces travel with -Z, reversible). Path nodes and a follow-path constraint split to the new issue.

---

## 408: PBR materials still get screen-space AO as a final-color post pass

+++
status: closed
priority: medium
kind: bug
labels: area:renderer, effort:m
milestone: Correctness
depends: 136
created: 2026-11-16T21:30:40Z
updated: 2026-11-20T06:32:00Z
closed: 2026-11-16T22:48:42Z
+++

Follow-up to #136. #136 moves screen-space ambient occlusion out of post-processing and into lighting **for Blinn-Phong only**: the setting becomes `SceneGraph.Environment.ambientOcclusion`, a depth prepass feeds an SSAO pass before shading, and Blinn-Phong multiplies only its ambient term by the occlusion factor.

PBR is deliberately left out of that change, because MetalSprocketsPBR has no screen-space occlusion input today — `SceneSprocketsPBR` only exposes the per-material occlusion texture (`PBRSceneGraph.swift`: `/// Ambient occlusion in red.` `public var occlusion: MTLTexture?`, bound as `kPBRTextureOcclusion`). Tracked upstream as MetalSprocketsPBR #24.

So after #136 lands, scenes using PBR materials still have the original defect from #136:

- AO darkens the **final lit color**, including direct lighting, specular highlights and emissive/unlit content, instead of only ambient and image-based lighting.
- Blinn-Phong and PBR scenes with the same `ambientOcclusion` settings look different.

Expected: PBR multiplies only its indirect/IBL terms by the screen-space occlusion factor, consuming the same SSAO texture produced by the prepass in #136, so AO behaves identically for both material types.

Blocked on MetalSprocketsPBR #24 (screen-space occlusion input in the PBR shader) and on #136 landing the prepass and the `Environment.ambientOcclusion` setting.

Unknown (not verified here): whether the SSAO texture produced in #136 is exposed in a form `SceneSprocketsPBR` can bind, or whether that plumbing is also part of this work.

---

## 409: No check that PBR and Blinn-Phong materials respond the same way to every rendering technique

+++
status: closed
priority: medium
kind: task
labels: area:renderer, effort:l
milestone: Correctness
created: 2026-11-16T23:06:43Z
updated: 2026-11-20T06:32:00Z
closed: 2026-11-17T06:10:00Z
+++

SceneSprockets applies many scene-wide techniques to meshes: shadows, fog, ambient occlusion, node opacity and fades, transparency sorting, transmission backdrops, color adjustment and vignette, soft particles, debug views, material channels, stereo and immersive rendering, GPU deformation, and others. Each material renderer implements its part of these on its own. Nothing checks that a PBR material and a Blinn-Phong material get the same treatment. Differences show up one at a time as bugs.

Known differences found so far:
- Faded closed meshes: Blinn-Phong draws depth first so the mesh blends once (#327); PBR and ShaderMaterial do not.
- Transmission backdrop: glass leaves out other meshes of its own renderer, so faded PBR objects behind PBR glass are missing (#327).
- Ambient occlusion: Blinn-Phong darkens only ambient light, PBR only image-based light (#136, #408). These are comparable but not the same term.

Missing: a list of each technique with how each renderer handles it, and tests that render the same scene with both material families and compare the effect of each technique.

- `2026-11-17T06:10:00Z`: Added MaterialParity.md (DocC) listing each scene-wide technique and how Blinn-Phong, PBR and shader materials handle it, and MaterialParityTests rendering the same scene with Blinn-Phong and PBR for baseline, hidden node, material opacity, fog, saturation, every debug view and morph targets. The tests found that PBRSceneMaterial(opacity:) left alphaMode opaque, so opacity had no effect; fixed. Not yet tested with both families: node fades, shadows, AO, transmission, material channels, stereo, soft particles (listed in the doc).

---

## 410: SwiftJolt dependency is pinned to 0.0.1, so newer SwiftJolt APIs are unavailable

+++
status: closed
priority: medium
kind: task
labels: area:physics, effort:s
milestone: Physics-and-Scene
created: 2026-11-16T23:33:44Z
updated: 2026-11-20T06:32:46Z
closed: 2026-11-17T06:14:47Z
+++

Package.swift depends on SwiftJolt `.upToNextMinor(from: "0.0.1")`. SwiftJolt has since added body options, sensors, collision layers and groups, query filters, user data, step listeners, physics settings, shape decorators, trace handlers and more (SwiftJolt issues #65–#98). None of these are released yet, so SceneSprocketsPhysics cannot use them.

## Proposed fix (per schwa)
Release a new SwiftJolt version and raise the dependency.

---

## 411: Physics bodies cannot be triggers

+++
status: closed
priority: medium
kind: feature
labels: area:physics, effort:s
milestone: Physics-and-Scene
depends: 410
created: 2026-11-16T23:34:11Z
updated: 2026-11-22T15:03:38Z
closed: 2026-11-22T15:03:38Z
+++

SceneGraph.PhysicsBody has no way to make a body detect overlaps without colliding (a trigger volume, like SceneKit contact-only bodies). Every body blocks every other body.

## Proposed fix (per schwa)
Use SwiftJolt's `BodyOptions.isSensor` / `PhysicsWorld.setIsSensor` together with its contact listener.

- `2026-11-22T15:03:38Z`: PhysicsBody.isTrigger makes a Jolt sensor body (set at creation or on change, waking bodies it overlaps), archived as isTrigger. Reporting the overlaps to the scene graph is #423.

---

## 412: Nodes cannot choose which other nodes their bodies collide with

+++
status: closed
priority: medium
kind: feature
labels: area:physics, effort:m
milestone: Physics-and-Scene
depends: 410
created: 2026-11-16T23:34:11Z
updated: 2026-11-22T15:15:36Z
closed: 2026-11-22T15:15:36Z
+++

All bodies in SceneGraphPhysicsWorld collide with all others (except static vs static). There is no equivalent of SceneKit's collisionBitMask, and no way to make, for example, debris pass through characters or parts of one ragdoll ignore each other.

## Proposed fix (per schwa)
Map node categories to SwiftJolt `CollisionLayers` (fixed when the world is created) and/or `CollisionGroup` + `CollisionGroupFilter`.

- `2026-11-22T15:15:36Z`: PhysicsBody.categoryBitMask/collisionBitMask (SceneKit names). Bodies collide only when each one's category is in the other's mask, enforced by a contact-validate listener; mask changes invalidate the contact cache and wake nearby bodies. Archived.

---

## 413: PhysicsBody has no damping, gravity, sleep or continuous-collision options

+++
status: closed
priority: low
kind: feature
labels: area:physics, effort:s
milestone: Physics-and-Scene
depends: 410
created: 2026-11-16T23:34:12Z
updated: 2026-11-22T16:32:26Z
closed: 2026-11-22T16:32:26Z
+++

SceneGraph.PhysicsBody only has type, shape, mass, friction and restitution. Linear/angular damping, a gravity factor (or not affected by gravity), whether the body may sleep, and continuous collision for fast bodies cannot be set. SceneKit exposes damping, isAffectedByGravity, allowsResting and continuousCollisionDetectionThreshold.

## Proposed fix (per schwa)
Pass SwiftJolt's `BodyOptions` (linearDamping, angularDamping, gravityFactor, allowSleeping, motionQuality: .linearCast, maxLinearVelocity) from makeBody.

- `2026-11-17T06:02:51Z`: Related: #260 (fast-moving objects jitter).
- `2026-11-22T16:32:26Z`: PhysicsBody.linearDamping, angularDamping, gravityFactor, allowsSleeping and usesContinuousCollision (Jolt linear-cast motion quality), applied at creation and on change (allowsSleeping rebuilds the body), archived when not default.

---

## 414: Physics bodies cannot be limited to some axes

+++
status: closed
priority: low
kind: feature
labels: area:physics, effort:s
milestone: Physics-and-Scene
depends: 410
created: 2026-11-16T23:34:12Z
updated: 2026-11-22T16:34:09Z
closed: 2026-11-22T16:34:09Z
+++

There is no way to lock a body's rotation or keep it in a plane (SceneKit angularVelocityFactor / velocityFactor). 2D-style scenes and upright characters need this.

## Proposed fix (per schwa)
Use SwiftJolt's `BodyOptions.allowedDegreesOfFreedom` (e.g. `.plane2D`, or translation only).

- `2026-11-22T16:34:09Z`: PhysicsBody.allowedMotion (Axes option set: per-axis translation/rotation, .translation, .plane2D, .all) maps to Jolt's allowed degrees of freedom; set at creation (changing it rebuilds the body); archived.

---

## 415: Changing a node's physicsBody throws away the body's motion

+++
status: closed
priority: low
kind: bug
labels: area:physics, effort:m
milestone: Correctness
depends: 410
created: 2026-11-16T23:34:12Z
updated: 2026-11-20T06:32:00Z
closed: 2026-11-17T06:23:38Z
+++

When a node's physicsBody description changes (e.g. friction, type or shape), sync() removes the Jolt body and adds a new one. The new body starts at rest, so a moving object stops dead, and contacts reset.

Repro:
1. Give a node a dynamic physicsBody and set a velocity.
2. Change its friction during the simulation.
3. Step: the node's velocity is now zero.

Expected: the body keeps its velocity; only the changed property changes.

## Proposed fix (per schwa)
Update the existing body with SwiftJolt's `setFriction`, `setRestitution`, `setMotionType(of:to:)`, `setShape(of:to:)`, `setMass`, rebuilding only when nothing else works.

---

## 416: Scaled and off-center shapes are approximated by rebuilding their geometry

+++
status: closed
priority: low
kind: enhancement
labels: area:physics, effort:s
milestone: Performance
depends: 410
created: 2026-11-16T23:34:12Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-17T14:11:45Z
+++

joltShape bakes the node's scale into each shape: spheres use the largest scale axis, capsules and cylinders mix X/Z scale, mesh and hull vertices are copied and scaled, and an off-center bounding box becomes a one-child compound. Non-uniform scale of round shapes is not exact, and scaled meshes duplicate vertex data.

## Proposed fix (per schwa)
Use SwiftJolt's `Shape.scaled` (with `isValidScale` / `validScale(closestTo:)`) and `Shape.rotatedTranslated`.

- `2026-11-17T14:11:45Z`: Fixed what Jolt can do exactly: an off-center bounding box is a RotatedTranslated shape instead of a one-child compound, and a scaled triangle mesh is a Scaled shape over the unscaled vertices instead of copied, scaled vertices. Left as they were, on purpose: spheres take the largest scale axis and capsules and cylinders mix X and Z, because Jolt only scales those uniformly (or uniformly in XZ), so a Scaled shape would be the same approximation (validScale(closestTo:)). Convex hulls are still built from scaled points, so the convex radius stays in world units; with a Scaled hull it would scale with the node (dice are scaled 0.0625). New test scaledMeshFloorCatchesABoxNearItsEdge; the existing boundingBoxAndMeshShapesComeFromTheMesh covers the off-center box. Behavior is meant to be the same, so both tests also pass without the change.

---

## 417: Finding the node of a physics body scans every entry

+++
status: closed
priority: low
kind: enhancement
labels: area:physics, effort:xs
milestone: Performance
depends: 410
created: 2026-11-16T23:34:12Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-17T13:47:36Z
+++

SceneGraphPhysicsWorld.node(of:) does a linear search over all entries. The slider constraint calls it for every sweep hit, every frame, so cost grows with scene size.

## Proposed fix (per schwa)
Store an index or key in SwiftJolt body user data (`BodyOptions.userData` / `userData(of:)`) or keep a BodyID→node dictionary.

- `2026-11-17T13:47:36Z`: Fixed. SceneGraphPhysicsWorld keeps an index from BodyID to its entry, updated where bodies are made and destroyed; node(of:) uses it instead of scanning every entry. Test nodeOfBodyFollowsTheGraph covers made, rebuilt (static to dynamic) and removed bodies; the existing slider constraint test also goes through node(of:). Not measured.

---

## 418: Slider constraint sweeps against every body and filters afterwards

+++
status: closed
priority: low
kind: enhancement
labels: area:physics, effort:s
milestone: Performance
depends: 410
created: 2026-11-16T23:34:12Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-17T14:12:47Z
+++

sliderConstraint casts against all bodies with castShapeAll and then discards hits on the node itself, its descendants and nodes outside categoryBitMask in Swift. Every excluded hit is still computed and allocated.

## Proposed fix (per schwa)
Pass a SwiftJolt `QueryFilter` (excludedBodies, shouldInclude, layers) to castShapeAll so Jolt skips them.

- `2026-11-17T14:12:47Z`: Fixed for the node and its descendants: the sweep passes their bodies to Jolt as QueryFilter.excludedBodies, found by walking the node's subtree, so Jolt never computes hits on them. Bodies outside categoryBitMask are still filtered after the sweep: excluding them up front would mean walking every body each call, or keeping a per-body category map in step with the nodes. New test sliderConstraintIgnoresItsOwnBodies (a node with a body on itself and on a child slides through them to the wall); it also passes without the change, since behavior is the same. Not measured.

---

## 419: Every dynamic node's transform is written each step, even when asleep

+++
status: closed
priority: low
kind: enhancement
labels: area:physics, effort:xs
milestone: Performance
depends: 410
created: 2026-11-16T23:34:12Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-17T13:51:39Z
+++

step() writes the pose of every dynamic body to its node every step. Sleeping bodies don't move, but their nodes are still written, which bumps the transform revision and costs time in large scenes.

## Proposed fix (per schwa)
Write only awake bodies, e.g. via SwiftJolt's `PhysicsWorld.activeBodies` or `isActive(_:)`.

- `2026-11-17T13:51:39Z`: Fixed. step() writes poses only for dynamic bodies that are in the world and awake (PhysicsWorld.isActive). Test sleepingBodiesDoNotWriteTheirNodes: a box comes to rest and sleeps, then a step leaves graph.revision unchanged; it failed before the fix. A sleeping body's last pose was written on the step it fell asleep.

---

## 420: No way to apply forces every physics sub-step

+++
status: closed
priority: low
kind: feature
labels: area:physics, effort:m
milestone: Physics-and-Scene
depends: 410
created: 2026-11-16T23:34:13Z
updated: 2026-11-22T16:57:20Z
closed: 2026-11-22T16:57:20Z
+++

Custom forces (wind, buoyancy, magnets, SceneKit-style physics fields) can only be applied once per step() call. With collisionSteps > 1 they are not re-applied per sub-step, and there is no hook that runs inside the simulation.

## Proposed fix (per schwa)
Expose SwiftJolt's `StepListener` (`addStepListener`) through SceneGraphPhysicsWorld.

- `2026-11-17T06:02:51Z`: Related: #436 (buoyancy).
- `2026-11-22T16:57:20Z`: SceneGraphPhysicsWorld.subStepHandler runs before every sub-step (each sub-step is its own Jolt update while it is set), with applyForce(_:to:at:) to add forces that Jolt clears after each sub-step. Fluids apply per sub-step too. SwiftJolt has no general StepListener wrapper, so this is done in SceneGraphPhysicsWorld.

---

## 421: Physics solver and sleep settings cannot be tuned

+++
status: closed
priority: low
kind: feature
labels: area:physics, effort:xs
milestone: Physics-and-Scene
depends: 410
created: 2026-11-16T23:34:13Z
updated: 2026-11-22T16:23:25Z
closed: 2026-11-22T16:23:25Z
+++

SceneGraphPhysicsWorld has no way to change solver iterations, baumgarte, penetration slop, sleep time or other world-wide settings. Stacks and joints that need more iterations cannot be fixed from SceneSprockets.

## Proposed fix (per schwa)
Expose SwiftJolt's `PhysicsWorld.settings` (`PhysicsSettings`).

- `2026-11-22T16:23:25Z`: SceneGraphPhysicsWorld.settings exposes SwiftJolt's PhysicsSettings (solver iterations, baumgarte, penetration slop, sleep time, allowSleeping, ...).

---

## 422: Jolt diagnostic messages go to stdout

+++
status: closed
priority: low
kind: enhancement
labels: area:physics, effort:xs
milestone: Physics-and-Scene
depends: 410
created: 2026-11-16T23:34:13Z
updated: 2026-11-22T15:44:14Z
closed: 2026-11-22T15:44:14Z
+++

Jolt prints its trace messages to stdout. They don't reach os.Logger, so they are missing from Console and unified logging, unlike the rest of SceneSprockets.

## Proposed fix (per schwa)
Install SwiftJolt's `JoltEngine.setTraceHandler` and forward to the package logger.

- `2026-11-22T15:44:14Z`: SceneGraphPhysicsWorld installs JoltEngine.setTraceHandler once, forwarding to the Physics os.Logger. No test: Jolt traces cannot be triggered on demand from the public API.

---

## 423: Physics contacts are not reported to the scene graph

+++
status: closed
priority: medium
kind: feature
labels: area:physics, effort:m
milestone: Physics-and-Scene
depends: 410
created: 2026-11-16T23:34:13Z
updated: 2026-11-22T15:24:18Z
closed: 2026-11-22T15:24:18Z
+++

There is no way to learn that two nodes' bodies started or stopped touching (SceneKit's SCNPhysicsContactDelegate). Games need this for hits, pickups and sounds; the Jolt world's contact listener is only reachable through `world` and reports BodyIDs, not nodes.

## Proposed fix (per schwa)
Wrap SwiftJolt's `ContactListener` (and `wereBodiesInContact`), map BodyIDs to nodes (user data), and deliver events on the caller's thread after step().

- `2026-11-22T15:24:18Z`: SceneGraphPhysicsWorld.contactHandler delivers Contact(phase: .began/.ended, nodeA, nodeB, point, normal, penetrationDepth) after each step on the caller's thread; contacts(of:) lists touching nodes. Sub-shape contacts are counted per body pair; Jolt's remove/re-add around sleep is not reported.

---

## 424: Hiding a node throws away its physics body's motion

+++
status: closed
priority: low
kind: bug
labels: area:physics, effort:m
milestone: Correctness
created: 2026-11-17T01:02:42Z
updated: 2026-11-20T06:32:00Z
closed: 2026-11-17T06:17:45Z
+++

SceneGraphPhysicsWorld.sync() only visits visible nodes, so hiding a node (or an ancestor) removes and destroys its Jolt body. Showing it again creates a new body at rest. Velocity, sleep state and contacts are lost.

Repro:
1. Give a node a dynamic physicsBody and set a velocity.
2. Hide the node, step, then show it again and step.
3. The node's velocity is now zero.

Expected: a hidden node's body is paused and resumes with its previous motion.

Related: #415 (same loss of motion when the physicsBody description changes).

---

## 425: A .mesh physics shape on a dynamic body is not rejected

+++
status: closed
priority: low
kind: bug
labels: area:physics, effort:xs
milestone: Correctness
created: 2026-11-17T01:02:42Z
updated: 2026-11-20T06:32:00Z
closed: 2026-11-17T06:12:11Z
+++

SceneGraph.PhysicsBody accepts shape .mesh with type .dynamic. Jolt only supports triangle-mesh shapes on static and kinematic bodies (SwiftJolt documents this on Shape.mesh). SceneGraphPhysicsWorld passes the combination straight to Jolt.

Behaviour of the resulting body is not verified; Jolt treats it as invalid, so expect wrong mass/inertia or a Jolt assert in debug builds.

Expected: the combination is reported clearly (error, warning or documented fallback) instead of reaching Jolt.

---

## 426: Degenerate .convexHull meshes crash physics sync

+++
status: closed
priority: low
kind: bug
labels: area:physics, effort:xs
milestone: Correctness
created: 2026-11-17T01:02:42Z
updated: 2026-11-20T06:32:00Z
closed: 2026-11-17T06:13:26Z
+++

For shape .convexHull, SceneGraphPhysicsWorld only checks that the mesh has at least 4 positions. If the points cannot form a hull (for example all identical or all on one line), SwiftJolt's Shape.convexHull stops the process with a precondition failure: "Could not build a convex hull from N points".

Repro:
1. Give a node a mesh whose positions are all the same point (or collinear), at least 4 of them.
2. Give it physicsBody shape .convexHull.
3. Call sync() or step(deltaTime:): the process traps.

Expected: the node gets no body (like an unusable mesh does today) or a reported error, not a crash.

---

## 427: Slider constraint keeps state for nodes that no longer exist

+++
status: closed
priority: low
kind: bug
labels: area:physics, effort:xs
milestone: Correctness
created: 2026-11-17T01:02:42Z
updated: 2026-11-20T06:32:00Z
closed: 2026-11-17T06:16:06Z
+++

sliderConstraint(radius:categoryBitMask:) stores the last position of every node it runs on in a dictionary keyed by ObjectIdentifier. Entries are never removed, so the dictionary grows as nodes come and go.

Because the key is ObjectIdentifier, a new node allocated at a freed node's address can also pick up the old node's stored position and sweep from there on its first run.

Expected: state for removed nodes is dropped.

---

## 428: Physics shapes lack height fields, planes, tapered cylinders and empty shapes

+++
status: closed
priority: low
kind: feature
labels: area:physics, effort:m
milestone: Physics-and-Scene
depends: 410
created: 2026-11-17T01:03:57Z
updated: 2026-11-22T16:55:29Z
closed: 2026-11-22T16:55:29Z
+++

PhysicsBody.Shape only offers box, sphere, capsule, cylinder, boundingBox, convexHull and mesh. Terrain has to use a triangle mesh, ground planes need a large box, and there is no shape for a body that only exists to be jointed or moved.

Context: SwiftJolt now has Shape.heightField (with block size / bits-per-sample options), .plane, .taperedCylinder and .empty.

- `2026-11-22T16:55:29Z`: PhysicsBody.Shape gains .heightField(samples:sampleCount:spacing:) (static/kinematic, centered on the node), .plane (node's +Y, static only), .taperedCylinder(height:topRadius:bottomRadius:) and .empty. Shape.allowedTypes says which body types can use each; unsupported combinations log once and get no body.

---

## 429: Physics surfaces cannot be tagged with a material

+++
status: closed
priority: low
kind: feature
labels: area:physics, effort:m
milestone: Physics-and-Scene
depends: 410
created: 2026-11-17T01:03:57Z
updated: 2026-11-22T16:51:37Z
closed: 2026-11-22T16:51:37Z
+++

There is no way to tag a node's collision surface (or individual mesh triangles) and find out which surface a ray or contact hit, e.g. to choose footstep sounds or decals.

Context: SwiftJolt now has PhysicsMaterial on plane/tapered-cylinder shapes, per-triangle user data on mesh shapes, and lookups from a hit's sub-shape (physicsMaterial(of:at:), triangleUserData(of:at:)).

- `2026-11-22T16:51:37Z`: PhysicsBody.surface tag; mesh shapes store each triangle's submesh index (Jolt triangle user data). SceneGraphPhysicsWorld.castRay(from:direction:) returns node, position, fraction, surface and submeshIndex; contacts report submeshIndexA/B. Archived.

---

## 430: Physics contacts report no impact strength

+++
status: closed
priority: low
kind: feature
labels: area:physics, effort:s
milestone: Physics-and-Scene
depends: 410
created: 2026-11-17T01:03:57Z
updated: 2026-11-22T16:35:37Z
closed: 2026-11-22T16:35:37Z
+++

Nothing tells the app how hard two bodies hit, so impact sounds, damage and particles can't be scaled by force.

Related: #423 (contacts are not reported at all).

Context: SwiftJolt now has Contact.estimateResponse (predicted impulses and velocities) and per-constraint applied impulses.

- `2026-11-22T16:35:37Z`: SceneGraphPhysicsWorld.Contact.impulse: the normal impulse Jolt's estimateResponse predicts for the first touch (N·s, summed over contact points), on .began; 0 for .ended and triggers.

---

## 431: No debug visualization of physics bodies

+++
status: closed
priority: low
kind: feature
labels: area:physics, effort:m
milestone: Physics-and-Scene
depends: 410
created: 2026-11-17T01:03:57Z
updated: 2026-11-22T16:49:06Z
closed: 2026-11-22T16:49:06Z
+++

There is no way to see collision shapes, bounding boxes, velocities or constraint limits drawn over the scene, which makes physics setups hard to debug.

Context: SwiftJolt's debugDraw now supports a body filter, constraint limits/frames, and a DebugDrawer with arrows, boxes, spheres, cones, etc.

- `2026-11-22T16:49:06Z`: SceneGraphPhysicsWorld.debugGeometry(settings:) (Jolt debugDraw collected as world-space lines/triangles), updateDebugNode(_:material:settings:device:) to show it as a mesh node, and ShaderMaterial.vertexColors() to draw it unlit in Jolt's colors.

---

## 432: Nodes cannot be joined with physics joints

+++
status: closed
priority: low
kind: feature
labels: area:physics, effort:l
milestone: Physics-and-Scene
depends: 410
created: 2026-11-17T01:03:57Z
updated: 2026-11-22T17:01:39Z
closed: 2026-11-22T17:01:39Z
+++

Two nodes' bodies cannot be connected with hinges, sliders, ball joints, fixed welds, swing-twist or six-DOF joints, and there is no way to break a joint when the load gets too high.

Context: SwiftJolt wraps these constraints, and now exposes motor/limit accessors and the impulse each joint applied per step.

- `2026-11-22T17:01:39Z`: SceneGraphPhysicsWorld.addJoint(_:between:and:breakingImpulse:) with PhysicsJoint.Kind fixed, ball, hinge, slider, distance, swingTwist and sixDOF (world-space anchors/axes; nil node = world), removeJoint, joints, jointBreakHandler; joints break when their per-step impulse passes breakingImpulse, and are dropped when a body is removed. PhysicsJoint.constraint exposes Jolt's motors/limits. Joints are runtime-only, not archived (like SCNPhysicsBehavior).

---

## 433: No character controller for nodes

+++
status: closed
priority: low
kind: feature
labels: area:physics, effort:l
milestone: Physics-and-Scene
depends: 410
created: 2026-11-17T01:03:57Z
updated: 2026-11-22T17:05:25Z
closed: 2026-11-22T17:05:25Z
+++

There is no way to drive a player or NPC node with a character controller (walking, slopes, stairs, standing on moving platforms); only plain rigid bodies.

Context: SwiftJolt has Character and VirtualCharacter, now including ground material/user data, slope checks, shape swapping (crouch) and full transform accessors.

- `2026-11-22T17:05:25Z`: CharacterController (Jolt VirtualCharacter wrapper, like RealityKit's CharacterControllerComponent): SceneGraphPhysicsWorld.addCharacter(for:height:radius:mass:maxSlopeAngle:), desiredVelocity, jump(speed:), isOnGround, walksStairs; updated after each physics update, writes the node's position (origin at the feet), rides moving platforms; removeCharacter. Inner capsule body so other bodies and rays see it.

---

## 434: No vehicle support for scene nodes

+++
status: open
priority: low
kind: feature
labels: area:physics, effort:xl
milestone: Physics-and-Scene
depends: 410
created: 2026-11-17T01:03:57Z
updated: 2026-11-23T02:11:50Z
+++

Cars, motorcycles and tracked vehicles cannot be built from scene nodes (body node + wheel nodes that follow the simulated wheels).

Context: SwiftJolt has wheeled, motorcycle and tracked vehicles, now with anti-roll bars, selectable wheel collision testers, wheel world/local transforms and detailed wheel state.

---

## 435: No ragdolls or animation-driven physics for skinned characters

+++
status: open
priority: low
kind: feature
labels: area:physics, effort:xl
milestone: Physics-and-Scene
depends: 410
created: 2026-11-17T01:03:57Z
updated: 2026-11-23T02:11:50Z
+++

A skinned character cannot go limp into a ragdoll, or have its bodies follow a keyframed animation.

Context: SwiftJolt has Ragdoll, Skeleton, SkeletonPose, SkeletonMapper and now SkeletalAnimation (sampling keyframes into a pose to drive ragdoll motors).

---

## 436: Bodies cannot float in water

+++
status: closed
priority: low
kind: feature
labels: area:physics, effort:s
depends: 410
created: 2026-11-17T01:03:57Z
updated: 2026-11-22T16:39:24Z
closed: 2026-11-22T16:39:24Z
+++

There is no water/fluid volume, so floating objects need hand-written forces.

Context: SwiftJolt now exposes Jolt's buoyancy impulse (applyBuoyancyImpulse) on PhysicsWorld and LockedBody.

- `2026-11-17T06:02:51Z`: Related: #420 (per-sub-step forces would be the natural place to apply buoyancy).
- `2026-11-22T16:39:24Z`: SceneGraphPhysicsWorld.fluids: Fluid regions (world-space box, surface at its top) with buoyancy factor, linear/angular drag and flow velocity; each step applies Jolt's buoyancy impulse to awake dynamic bodies overlapping a fluid. Per-sub-step application stays with #420.

---

## 437: No cloth or soft bodies

+++
status: open
priority: low
kind: feature
labels: area:physics, effort:xl
milestone: Physics-and-Scene
depends: 410
created: 2026-11-17T01:03:57Z
updated: 2026-11-23T02:11:50Z
+++

Nodes cannot be simulated as cloth or other soft bodies.

Nodes cannot be simulated as rope either (from SceneSprocketsAddOns#31).

Context: SwiftJolt has soft bodies (with object layer, collision group and bulk face creation). Reading back simulated vertices is still missing upstream (SwiftJolt #52).

---

## 438: Physics worker threads cannot be configured

+++
status: closed
priority: low
kind: feature
labels: area:physics, effort:xs
milestone: Physics-and-Scene
depends: 410
created: 2026-11-17T01:03:57Z
updated: 2026-11-22T16:24:57Z
closed: 2026-11-22T16:24:57Z
+++

SceneGraphPhysicsWorld always uses SwiftJolt's default job system and thread count; an app can't limit physics threads (e.g. on low-power devices) or pick Jolt's own pool.

Context: PhysicsWorld.init now takes jobSystem: JobSystemKind (user-interactive pool or Jolt's pool, with a thread count).

- `2026-11-22T16:24:57Z`: SceneGraphPhysicsWorld.init takes jobSystem: JobSystemKind (SwiftJolt's user-interactive pool or Jolt's pool, with a thread count; 0 runs on the calling thread).

---

## 439: Physics bodies cannot be woken or put to sleep on demand

+++
status: closed
priority: low
kind: feature
labels: area:physics, effort:xs
milestone: Physics-and-Scene
depends: 410
created: 2026-11-17T01:03:57Z
updated: 2026-11-22T16:26:18Z
closed: 2026-11-22T16:26:18Z
+++

There is no API to wake a sleeping body, put one to sleep, or wake everything in a region (e.g. after an explosion or when a level section becomes active).

Related: #413 (sleep options).

Context: SwiftJolt now has activate/deactivate for one or many bodies and activateBodies(inBoxFrom:to:).

- `2026-11-22T16:26:18Z`: SceneGraphPhysicsWorld.isAwake(_:), wake(_:), sleep(_:) and wakeBodies(in:) (world-space box).

---

## 440: Keynote demo has no metaballs slide

+++
status: closed
priority: low
kind: feature
created: 2026-11-17T01:08:26Z
updated: 2026-11-17T01:21:27Z
closed: 2026-11-17T01:21:27Z
+++

The keynote demo (KeynoteDemo.swift) shows add-ons such as point clouds and terrain, but not the raymarched signed distance shapes from SceneSprocketsAddOns (SceneSprocketsAddOns#3). Metaballs appear only in the standalone Metaballs demo.

---

## 441: Keynote slides have no per-slide settings to tweak during a demo

+++
status: closed
priority: low
kind: feature
labels: area:demo
created: 2026-11-17T01:15:37Z
updated: 2026-11-17T02:08:52Z
closed: 2026-11-17T02:08:52Z
+++

Keynote slides have no way to expose slide-specific settings or actions. The deck settings are global only.

Many demo slides would benefit from live controls while presenting, for example:
- Physics/dice slide: a "roll dice" action
- Metaballs slide (#440): add metaballs, change count or parameters
- Other slides: toggle features, adjust parameters, trigger effects

Expected: each slide can declare its own settings/actions, and the presenter can change them while the slide is shown.

---

## 442: SceneSprocketsPhysicsTests intermittently crash with SIGSEGV on CI

+++
status: open
priority: medium
kind: bug
labels: area:physics, effort:m, investigate, deferred
milestone: Physics-and-Scene
created: 2026-11-17T01:25:42Z
updated: 2026-11-23T02:14:51Z
+++

The physics test process sometimes crashes on CI. The crash is intermittent: the next CI run passed, and 3 local runs passed.

Seen in GitHub Actions run 43992484310 (Swift workflow, 'Test (macOS)', Xcode 27.2, macOS 27.0.1, arm64e):

```
error: Process '.../swiftpm-testing-helper --test-bundle-path .../SceneSprocketsPhysicsTests.xctest/Contents/MacOS/SceneSprocketsPhysicsTests ... --testing-library swift-testing' exited with unexpected signal code 11
Note: Some test targets reported failures:
  - SceneSprocketsPhysicsTests (Swift Testing)
```

Tests that had started but not reported a result at the time of the crash include: kinematicBodyFollowsItsNodeAndPushes, boundingBoxAndMeshShapesComeFromTheMesh, bodiesFollowTheGraph, dynamicBoxFallsAndRestsOnStaticFloor, velocityLaunchesANode, tumblingScaledBodyKeepsItsScale, sliderConstraintStopsAtWallAndSlides, dynamicNodeUnderScaledParentKeepsItsScale.

Tests run in parallel. Reproduced locally (about 1 in 15 runs, SwiftJolt 0.0.3):

```
Bad pointer dereference at 0x9, Thread 3:
0 JPH::HashTable<JPH::PhysicsSystem*, pair<JPH::PhysicsSystem*, JPH_PhysicsSystem*>, ...>::InsertKey<false>
1 JPH_PhysicsSystem_Create + 600
2 PhysicsWorld.init(engine:gravity:...) (SwiftJolt JoltPhysics.swift:438)
3 SceneGraphPhysicsWorld.init(sceneGraph:gravity:) (SceneGraphPhysicsWorld.swift:45)
```

Likely cause: joltc keeps a process-wide map from JPH::PhysicsSystem* to JPH_PhysicsSystem* and inserts into it without a lock, so two threads creating physics worlds at once race. Any app creating worlds on several threads would hit it too. Waiting on SwiftJolt#104.

---

## 443: Standalone demos duplicate or sit outside the keynote

+++
status: closed
priority: low
kind: task
labels: area:demo, effort:m, has-subtasks
milestone: Demo
depends: 678, 679, 680, 681
created: 2026-11-17T02:19:23Z
updated: 2026-12-02T18:45:58Z
closed: 2026-12-02T18:45:58Z
+++

The demo app has standalone demos besides the keynote (Shadows, Gears, Dice, Metaballs, SceneKit Features, and others). Some show features the keynote already covers; others show features the keynote does not cover at all. Two places to maintain the same showcases.

Expected: each standalone demo is either merged into the keynote as a slide (or slide controls), or removed if the keynote already covers it well.

Overlap today:
- Shadows: overlaps the Shadows and Fog slides.
- SDF: overlaps the Metaballs slide.
- SceneKit Features: overlaps shapes, lights, actions, constraints, fog, shaders and category masks.
- Many Lights: the keynote now has a Many Lights slide (#611).
- Dice: the keynote's Physics slide uses its dice.
- Gears: generated meshes, not in the keynote.
- Tree Appreciator: its own two-view layout, which a slide cannot host (#248 deferred).

Open question: which to fold in and remove? Proposed: fold Shadows and SDF into their slides' controls and remove them; remove SceneKit Features and Many Lights; keep Dice, Gears and Tree Appreciator as standalone showcases.

- `2026-12-02T17:29:18Z`: Per schwa (2026-12-02): the keynote deck should cover everything the standalone demos show; Gears is out of scope. Gaps filed as #678-#681.
- `2026-12-02T18:45:58Z`: The app now lists only the keynote. SceneKit Features, Shadows, Many Lights, SDF, Dice and Gears moved to the test target as test scenes (TestScenes) so their golden and unit tests keep running; Tree Appreciator is unlisted but its code stays. Dice tray/die helpers are shared via Dice in Sources; the keynote has its own copy of the SDF shapes.

---

## 444: Renderers cannot draw non-mesh content into the shadow map

+++
status: closed
priority: medium
kind: feature
created: 2026-11-17T02:32:02Z
updated: 2026-11-17T02:55:51Z
closed: 2026-11-17T02:55:51Z
+++

Shadows.prepare only collects shadow casters from triangle meshes (MeshEntry positions). A MaterialRenderer whose content is not its mesh, such as a raymarched SDF shape or a voxel grid traced in the fragment shader, has no way to draw its own depth into the shadow map. Those objects receive shadows but never cast them.

Seen in SceneSprocketsAddOns #40 (SDF shapes) and #46 (voxel grids).

---

## 445: Custom renderers cannot get the PBR renderer's lighting inputs

+++
status: closed
priority: medium
kind: feature
created: 2026-11-17T02:32:02Z
updated: 2026-11-17T02:55:51Z
closed: 2026-11-17T02:55:51Z
+++

PBRMaterialRenderer.lighting(context:cameraPosition:) is internal. A renderer outside SceneSprocketsPBR that shades its own fragments with PBRLighting.h cannot build the same PBRLighting (lights with shadow slices, environment, intensity, exposure, rotation, ambient occlusion) as PBR meshes in the scene, so its surfaces do not match them.

Seen in SceneSprocketsAddOns #41 (SDF shapes) and #45 (voxel grids). Needs MetalSprocketsPBR to expose its frame bindings too.

---

## 446: Keynote Scene Graph slide has no per-slide controls

+++
status: closed
priority: low
kind: feature
labels: area:demo
created: 2026-11-17T05:01:30Z
updated: 2026-11-17T05:19:04Z
closed: 2026-11-17T05:19:04Z
+++

Useful controls: orbit speed (time scale), pause orbits, toggle orbit paths.

The slide has no controls in the inspector's per-slide section (#441), so the presenter cannot change it while it is shown.

- `2026-11-17T05:19:04Z`: Implemented: slide controls in KeynoteDemo.slideParameters(for:)/slideActions(for:), applied in updateSlideControls.

---

## 447: Keynote Materials slide has no per-slide controls

+++
status: closed
priority: low
kind: feature
labels: area:demo
created: 2026-11-17T05:01:30Z
updated: 2026-11-17T05:19:04Z
closed: 2026-11-17T05:19:04Z
+++

Useful controls: pause rotation, light intensity/direction, toggle between Blinn-Phong/PBR rows only.

The slide has no controls in the inspector's per-slide section (#441), so the presenter cannot change it while it is shown.

- `2026-11-17T05:19:04Z`: Implemented: slide controls in KeynoteDemo.slideParameters(for:)/slideActions(for:), applied in updateSlideControls.

---

## 448: Keynote Lights slide has no per-slide controls

+++
status: closed
priority: low
kind: feature
labels: area:demo
created: 2026-11-17T05:01:30Z
updated: 2026-11-17T05:19:04Z
closed: 2026-11-17T05:19:04Z
+++

Useful controls: number of lights, light intensity, light range, orbit speed, toggle each colored light.

The slide has no controls in the inspector's per-slide section (#441), so the presenter cannot change it while it is shown.

- `2026-11-17T05:19:04Z`: Implemented: slide controls in KeynoteDemo.slideParameters(for:)/slideActions(for:), applied in updateSlideControls.

---

## 449: Keynote Shadows slide has no per-slide controls

+++
status: closed
priority: low
kind: feature
labels: area:demo
created: 2026-11-17T05:01:30Z
updated: 2026-11-17T05:19:04Z
closed: 2026-11-17T05:19:04Z
+++

Useful controls: sun direction (angle slider), toggle shadows on/off for comparison, pause the torus.

The slide has no controls in the inspector's per-slide section (#441), so the presenter cannot change it while it is shown.

- `2026-11-17T05:19:04Z`: Implemented: slide controls in KeynoteDemo.slideParameters(for:)/slideActions(for:), applied in updateSlideControls.

---

## 450: Keynote Fog slide has no per-slide controls

+++
status: closed
priority: low
kind: feature
labels: area:demo
created: 2026-11-17T05:01:30Z
updated: 2026-11-17T05:19:04Z
closed: 2026-11-17T05:19:04Z
+++

Useful controls: fog start and end distance, fog color, toggle fog on/off.

The slide has no controls in the inspector's per-slide section (#441), so the presenter cannot change it while it is shown.

- `2026-11-17T05:19:04Z`: Implemented: slide controls in KeynoteDemo.slideParameters(for:)/slideActions(for:), applied in updateSlideControls.

---

## 451: Keynote Opacity & Fades slide has no per-slide controls

+++
status: closed
priority: low
kind: feature
labels: area:demo
created: 2026-11-17T05:01:30Z
updated: 2026-11-17T05:19:04Z
closed: 2026-11-17T05:19:04Z
+++

Useful controls: restart the staggered fade sequence, fade duration, a fixed opacity slider instead of the loop.

The slide has no controls in the inspector's per-slide section (#441), so the presenter cannot change it while it is shown.

- `2026-11-17T05:19:04Z`: Implemented: slide controls in KeynoteDemo.slideParameters(for:)/slideActions(for:), applied in updateSlideControls.

---

## 452: Keynote Blend Modes slide has no per-slide controls

+++
status: closed
priority: low
kind: feature
labels: area:demo
created: 2026-11-17T05:01:30Z
updated: 2026-11-17T05:19:04Z
closed: 2026-11-17T05:19:04Z
+++

Useful controls: disc color, alpha-mode opacity, pause the sliding stripe wall.

The slide has no controls in the inspector's per-slide section (#441), so the presenter cannot change it while it is shown.

- `2026-11-17T05:19:04Z`: Implemented: slide controls in KeynoteDemo.slideParameters(for:)/slideActions(for:), applied in updateSlideControls.

---

## 453: Keynote Glass slide has no per-slide controls

+++
status: closed
priority: low
kind: feature
labels: area:demo
created: 2026-11-17T05:01:30Z
updated: 2026-11-17T05:19:04Z
closed: 2026-11-17T05:19:04Z
+++

Useful controls: glass roughness, thickness, transmission amount, pause rotation.

The slide has no controls in the inspector's per-slide section (#441), so the presenter cannot change it while it is shown.

- `2026-11-17T05:19:04Z`: Implemented: slide controls in KeynoteDemo.slideParameters(for:)/slideActions(for:), applied in updateSlideControls.

---

## 454: Keynote PBR Extensions slide has no per-slide controls

+++
status: closed
priority: low
kind: feature
labels: area:demo
created: 2026-11-17T05:01:30Z
updated: 2026-11-17T05:19:04Z
closed: 2026-11-17T05:19:04Z
+++

Useful controls: toggle sheen, clearcoat, diffuse transmission and iridescence individually; pause rotation; back light intensity.

The slide has no controls in the inspector's per-slide section (#441), so the presenter cannot change it while it is shown.

- `2026-11-17T05:19:04Z`: Implemented: slide controls in KeynoteDemo.slideParameters(for:)/slideActions(for:), applied in updateSlideControls.

---

## 455: Keynote Custom Shaders slide has no per-slide controls

+++
status: closed
priority: low
kind: feature
labels: area:demo
created: 2026-11-17T05:01:30Z
updated: 2026-11-17T05:19:04Z
closed: 2026-11-17T05:19:04Z
+++

Useful controls: rim color, pick shader per shape, pause rotation.

The slide has no controls in the inspector's per-slide section (#441), so the presenter cannot change it while it is shown.

- `2026-11-17T05:19:04Z`: Implemented: slide controls in KeynoteDemo.slideParameters(for:)/slideActions(for:), applied in updateSlideControls.

---

## 456: Keynote Video Textures slide has no per-slide controls

+++
status: closed
priority: low
kind: feature
labels: area:demo
created: 2026-11-17T05:01:30Z
updated: 2026-11-17T05:19:04Z
closed: 2026-11-17T05:19:04Z
+++

Useful actions: play/pause and restart the video.

The slide has no controls in the inspector's per-slide section (#441), so the presenter cannot change it while it is shown.

- `2026-11-17T05:19:04Z`: Implemented: slide controls in KeynoteDemo.slideParameters(for:)/slideActions(for:), applied in updateSlideControls.

---

## 457: Keynote glTF & Model I/O slide has no per-slide controls

+++
status: closed
priority: low
kind: feature
labels: area:demo
created: 2026-11-17T05:01:30Z
updated: 2026-11-17T05:19:04Z
closed: 2026-11-17T05:19:04Z
+++

Useful controls: pause/restart the imported animation, playback speed, toggle firefly trails.

The slide has no controls in the inspector's per-slide section (#441), so the presenter cannot change it while it is shown.

- `2026-11-17T05:19:04Z`: Implemented: slide controls in KeynoteDemo.slideParameters(for:)/slideActions(for:), applied in updateSlideControls.

---

## 458: Keynote Actions slide has no per-slide controls

+++
status: closed
priority: low
kind: feature
labels: area:demo
created: 2026-11-17T05:01:30Z
updated: 2026-11-17T05:19:04Z
closed: 2026-11-17T05:19:04Z
+++

Useful controls: restart the staggered hops so they line up again, hop duration.

The slide has no controls in the inspector's per-slide section (#441), so the presenter cannot change it while it is shown.

- `2026-11-17T05:19:04Z`: Implemented: slide controls in KeynoteDemo.slideParameters(for:)/slideActions(for:), applied in updateSlideControls.

---

## 459: Keynote Implicit Animation slide has no per-slide controls

+++
status: closed
priority: low
kind: feature
labels: area:demo
created: 2026-11-17T05:01:30Z
updated: 2026-11-17T05:19:04Z
closed: 2026-11-17T05:19:04Z
+++

Shuffles run on a fixed 1.6 s timer. Useful: a Shuffle action, auto-shuffle toggle, transaction duration and timing mode.

The slide has no controls in the inspector's per-slide section (#441), so the presenter cannot change it while it is shown.

- `2026-11-17T05:19:04Z`: Implemented: slide controls in KeynoteDemo.slideParameters(for:)/slideActions(for:), applied in updateSlideControls.

---

## 460: Keynote Constraints slide has no per-slide controls

+++
status: closed
priority: low
kind: feature
labels: area:demo
created: 2026-11-17T05:01:31Z
updated: 2026-11-17T05:19:04Z
closed: 2026-11-17T05:19:04Z
+++

Useful controls: orbit speed, pause the ball, number of cones, toggle the look-at constraint to show the difference.

The slide has no controls in the inspector's per-slide section (#441), so the presenter cannot change it while it is shown.

- `2026-11-17T05:19:04Z`: Implemented: slide controls in KeynoteDemo.slideParameters(for:)/slideActions(for:), applied in updateSlideControls.

---

## 461: Keynote Animation Blending slide has no per-slide controls

+++
status: closed
priority: low
kind: feature
labels: area:demo
created: 2026-11-17T05:01:31Z
updated: 2026-11-17T05:19:04Z
closed: 2026-11-17T05:19:04Z
+++

The blend weight sweeps on a sine. Useful: a manual blend weight slider (bounce to sway) with an auto-sweep toggle, playback speed.

The slide has no controls in the inspector's per-slide section (#441), so the presenter cannot change it while it is shown.

- `2026-11-17T05:19:04Z`: Implemented: slide controls in KeynoteDemo.slideParameters(for:)/slideActions(for:), applied in updateSlideControls.

---

## 462: Keynote Deformation slide has no per-slide controls

+++
status: closed
priority: low
kind: feature
labels: area:demo
created: 2026-11-17T05:01:31Z
updated: 2026-11-17T05:19:04Z
closed: 2026-11-17T05:19:04Z
+++

Weights and bend follow sines. Useful: manual sliders for the two morph weights and the tube bend, with an animate toggle.

The slide has no controls in the inspector's per-slide section (#441), so the presenter cannot change it while it is shown.

- `2026-11-17T05:19:04Z`: Implemented: slide controls in KeynoteDemo.slideParameters(for:)/slideActions(for:), applied in updateSlideControls.

---

## 463: Keynote Particles slide has no per-slide controls

+++
status: closed
priority: low
kind: feature
labels: area:demo
created: 2026-11-17T05:01:31Z
updated: 2026-11-17T05:19:04Z
closed: 2026-11-17T05:19:04Z
+++

Useful: restart all emitters, toggle campfire/geyser/fireworks individually, emission rate scale.

The slide has no controls in the inspector's per-slide section (#441), so the presenter cannot change it while it is shown.

- `2026-11-17T05:19:04Z`: Implemented: slide controls in KeynoteDemo.slideParameters(for:)/slideActions(for:), applied in updateSlideControls.

---

## 464: Keynote Mesh Emitters slide has no per-slide controls

+++
status: closed
priority: low
kind: feature
labels: area:demo
created: 2026-11-17T05:01:31Z
updated: 2026-11-17T05:19:04Z
closed: 2026-11-17T05:19:04Z
+++

The fox restarts only on slide arrival. Useful: a Restart action, choose flames or sparks, emission rate.

The slide has no controls in the inspector's per-slide section (#441), so the presenter cannot change it while it is shown.

- `2026-11-17T05:19:04Z`: Implemented: slide controls in KeynoteDemo.slideParameters(for:)/slideActions(for:), applied in updateSlideControls.

---

## 465: Keynote Post-Processing slide has no per-slide controls

+++
status: closed
priority: low
kind: feature
labels: area:demo
created: 2026-11-17T05:01:31Z
updated: 2026-11-17T05:19:04Z
closed: 2026-11-17T05:19:04Z
+++

Grades cycle on a timer. Useful: pick a grade, auto-cycle toggle, and exposure/contrast/saturation/vignette sliders.

The slide has no controls in the inspector's per-slide section (#441), so the presenter cannot change it while it is shown.

- `2026-11-17T05:19:04Z`: Implemented: slide controls in KeynoteDemo.slideParameters(for:)/slideActions(for:), applied in updateSlideControls.

---

## 466: Keynote Level of Detail slide has no per-slide controls

+++
status: closed
priority: low
kind: feature
labels: area:demo
created: 2026-11-17T05:01:31Z
updated: 2026-11-17T05:19:04Z
closed: 2026-11-17T05:19:04Z
+++

Useful: manual distance slider instead of the sine motion, LOD switch distances, a toggle to show which level is active (e.g. tint).

The slide has no controls in the inspector's per-slide section (#441), so the presenter cannot change it while it is shown.

- `2026-11-17T05:19:04Z`: Implemented: slide controls in KeynoteDemo.slideParameters(for:)/slideActions(for:), applied in updateSlideControls.

---

## 467: Keynote Performance slide has no per-slide controls

+++
status: closed
priority: low
kind: feature
labels: area:demo
created: 2026-11-17T05:01:31Z
updated: 2026-11-17T05:19:04Z
closed: 2026-11-17T05:19:04Z
+++

Crate count is fixed (crateGridSize). Useful: crate count slider, pause the wave, show frame time.

The slide has no controls in the inspector's per-slide section (#441), so the presenter cannot change it while it is shown.

- `2026-11-17T05:19:04Z`: Implemented: slide controls in KeynoteDemo.slideParameters(for:)/slideActions(for:), applied in updateSlideControls.

---

## 468: Keynote SwiftECS World slide has no per-slide controls

+++
status: closed
priority: low
kind: feature
labels: area:demo
created: 2026-11-17T05:01:31Z
updated: 2026-11-17T05:19:04Z
closed: 2026-11-17T05:19:04Z
+++

Useful: boid count, separation/alignment/cohesion weights, a Scatter/Reset action.

The slide has no controls in the inspector's per-slide section (#441), so the presenter cannot change it while it is shown.

- `2026-11-17T05:19:04Z`: Implemented: slide controls in KeynoteDemo.slideParameters(for:)/slideActions(for:), applied in updateSlideControls.

---

## 469: Keynote Gizmos slide has no per-slide controls

+++
status: closed
priority: low
kind: feature
labels: area:demo
created: 2026-11-17T05:01:31Z
updated: 2026-11-17T05:19:04Z
closed: 2026-11-17T05:19:04Z
+++

Gizmo mode cycles every 2.5 s. Useful: pick translate/rotate/scale, auto-cycle toggle, Reset Box action.

The slide has no controls in the inspector's per-slide section (#441), so the presenter cannot change it while it is shown.

- `2026-11-17T05:19:04Z`: Implemented: slide controls in KeynoteDemo.slideParameters(for:)/slideActions(for:), applied in updateSlideControls.

---

## 470: Keynote Debug Views slide has no per-slide controls

+++
status: closed
priority: low
kind: feature
labels: area:demo
created: 2026-11-17T05:01:31Z
updated: 2026-11-17T05:19:04Z
closed: 2026-11-17T05:19:04Z
+++

Modes cycle every 2 s. Useful: pick a debug mode, auto-cycle toggle.

The slide has no controls in the inspector's per-slide section (#441), so the presenter cannot change it while it is shown.

- `2026-11-17T05:19:04Z`: Implemented: slide controls in KeynoteDemo.slideParameters(for:)/slideActions(for:), applied in updateSlideControls.

---

## 471: Keynote Point Clouds slide has no per-slide controls

+++
status: closed
priority: low
kind: feature
labels: area:demo
created: 2026-11-17T05:01:31Z
updated: 2026-11-17T05:19:04Z
closed: 2026-11-17T05:19:04Z
+++

Useful: point count, point size, rotation speed.

The slide has no controls in the inspector's per-slide section (#441), so the presenter cannot change it while it is shown.

- `2026-11-17T05:19:04Z`: Implemented: slide controls in KeynoteDemo.slideParameters(for:)/slideActions(for:), applied in updateSlideControls.

---

## 472: Keynote Terrain slide has no per-slide controls

+++
status: closed
priority: low
kind: feature
labels: area:demo
created: 2026-11-17T05:01:31Z
updated: 2026-11-17T05:19:04Z
closed: 2026-11-17T05:19:04Z
+++

Useful: height exaggeration, terrain style, sun direction, rotation speed.

The slide has no controls in the inspector's per-slide section (#441), so the presenter cannot change it while it is shown.

- `2026-11-17T05:19:04Z`: Implemented: slide controls in KeynoteDemo.slideParameters(for:)/slideActions(for:), applied in updateSlideControls.

---

## 473: Keynote Thank You slide has no per-slide controls

+++
status: closed
priority: low
kind: feature
labels: area:demo
created: 2026-11-17T05:01:31Z
updated: 2026-11-17T05:19:04Z
closed: 2026-11-17T05:19:04Z
+++

The finale starts only on slide arrival. Useful: a Replay Finale action.

The slide has no controls in the inspector's per-slide section (#441), so the presenter cannot change it while it is shown.

- `2026-11-17T05:19:04Z`: Implemented: slide controls in KeynoteDemo.slideParameters(for:)/slideActions(for:), applied in updateSlideControls.

---

## 474: Keynote Mesh Emitters slide: fox particles do not start reliably

+++
status: closed
priority: medium
kind: bug
labels: area:demo
created: 2026-11-17T05:19:17Z
updated: 2026-11-17T05:32:07Z
closed: 2026-11-17T05:32:07Z
+++

On the keynote's Mesh Emitters slide, the fox's surface particles (flames, then sparks) often do not start when the slide is shown. It appeared before the per-slide controls work (#446–#473).

Steps:
1. Run the demo app and open the Keynote demo.
2. Go to the Mesh Emitters slide, by arrow keys or the Slide picker.
3. Wait for the fox to catch fire.

Expected: the fox catches fire shortly after the slide shows, every time.
Actual: often no particles appear. It is not known yet which ways of reaching the slide fail.

- `2026-11-17T05:32:07Z`: Cause (likely; not reproduced in the live app): ScenePresenter steps at 90 Hz and the renderer draws the latest snapshot on its own schedule. A snapshot made before the fox's ignition could be drawn after BurningFox applied the new description and set the emitter mesh. SceneParticleSystem.runtime(description:generation:) then re-applied the older description, which rebuilt the emitters without a mesh, and BurningFox never set it again. Fix: only apply newer generations (test olderFrameDoesNotReapplyAnOlderDescription), and BurningFox re-attaches the mesh to any emitter that lacks it.

---

## 475: SwiftUI code has not been reviewed against the swiftui-pro and swiftui-house-rules skills

+++
status: closed
priority: medium
kind: task
labels: area:ui, effort:m
milestone: Performance
created: 2026-11-17T06:04:19Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-17T06:52:40Z
+++

The SwiftUI code (SceneView and other UI in Sources, the demo app, SceneSprocketsComposer) has not had a review with the swiftui-pro, swiftui-house-rules and swiftui-specialist skills. Possible problems such as deprecated APIs, state management, view identity and performance are not known.

Expected: a review of all SwiftUI code; each finding fixed or filed as its own issue.

\- `2026-11-17T06:52:40Z`: Review done with swiftui-pro, swiftui-house-rules and swiftui-specialist over the 51 files with SwiftUI code: SceneView and the UI in Sources, the demo package and app, the tutorials and SceneSprocketsComposer.

Fixed in this change (demo):
- SceneDemoView stored frame timing in its own @State every frame, which re-evaluated the whole view (SceneView, toolbar, inspector) every frame. It now lives in an @Observable object read only by a small badge view.
- SceneDemoView toolbar: one Button with an optional keyboard shortcut instead of two branches.
- Demo NodeInspectorView: FormatStyle instead of String(format:) and '%.2f' specifiers; fill + stroke instead of the deprecated overlay(_:).

Filed: #485 (SceneView body depends on every node), #486 (selected node lookup walks the scene), #487 (BlinnPhongMaterialRenderer made in a body), #488 (MaterialSectionView update boundary), #489 (models built in view init), #490 (stale dragged node), #491 (swallowed material edit errors), #492 (Tree Appreciator accessibility), #493 (computed view sections).

Checked and clean: no closure-based Binding initializers, ObservableObject family, NavigationView, foregroundColor, cornerRadius, tabItem, one-parameter onChange, PreviewProvider, AnyView in views, GeometryReader, EnvironmentKey types (uses @Entry), DispatchQueue. Every @State is private. Every app-level @Observable class is @MainActor. SceneGraph and SceneGraph.Node are @Observable without @MainActor on purpose: they are library types used off the main actor (see #476 findings).

---

## 476: Swift concurrency has not been reviewed against the swift-concurrency-pro skill

+++
status: closed
priority: medium
kind: task
labels: area:scenegraph, effort:m
milestone: Performance
created: 2026-11-17T06:04:19Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-17T06:39:14Z
+++

Concurrency in the package (ScenePresenter, the main-actor scene graph, rendering on other threads, particle runtime locking, nonisolated(unsafe) uses, physics worker threads) has not had a review with the swift-concurrency-pro skill. Data races and isolation mistakes are found one at a time as bugs (for example #474, #442).

Expected: a review of the package and demo code; each finding fixed or filed as its own issue.

\- `2026-11-17T06:39:14Z`: Review done with the swift-concurrency-pro skill over Sources, the demo package and app, the tutorials and SceneSprocketsComposer.

Fixed in this change:
- NodeRenderCache.deformation was read and written from the main thread (hit testing, public MeshEntry.deformed) and the render thread (shadow casters, CPU fallback) with no lock; test deformedIsSafeFromSeveralThreads crashed with SIGSEGV 3 of 3 runs before the fix. Now locked.
- Keynote Glass and PBR Extensions slide controls changed live PBR materials in place; they now replace the node's material.
- TreeAppreciator GameModel: the delayed 'complete' task could fire after a new pair started; it is now cancelled.
- SceneParticleSystem doc said only immersive spaces render off the main thread; SceneView does too.

Filed: #478 (Shadows), #479 (PBR materials and renderer), #480 (particle runtime on the editing thread), #481 (two views on one scene), #482 (unchecked Sendable by convention), #483 (Swift 5 mode app targets), #484 (ComposerDocument observers). Already tracked: #442 (creating physics worlds on two threads).

Checked and found sound: the 22 nonisolated(unsafe) static caches (all lock-guarded), BatchPlanCache, SceneTextMeshCache, CPUReadableCache, SceneViewFrames, ScenePresenter.Shared, ComposerDocument's off-main snapshot path, MissingRendererWarning, Revision's atomic counter, VideoTexture, the Presentation snapshot (values copied from nodes, #387/#389). No actors, continuations, AsyncStreams, DispatchQueues or MainActor.run in the code; Task.detached only in tests.

---

## 477: Codebase architecture has not been reviewed with the improve-codebase-architecture skill

+++
status: closed
priority: medium
kind: task
labels: area:scenegraph, effort:m, has-subtasks
milestone: Performance
depends: 589, 590, 591, 592, 593
created: 2026-11-17T06:04:19Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-20T05:52:58Z
+++

The codebase has not had an architecture review with the improve-codebase-architecture skill. Coupling, shallow modules and logic spread over many places (for example demos listed twice, #115; each material renderer handling scene-wide techniques on its own, #409) are found only one at a time.

Expected: a review that lists architecture problems; each one filed as its own issue.

---

## 478: Shadows object is changed on the main thread while the render thread uses it

+++
status: closed
priority: medium
kind: bug
labels: area:renderer, effort:m
milestone: Performance
created: 2026-11-17T06:39:06Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-17T07:05:50Z
+++

Shadows is a class with public settings (intensity, softness, color, resolution, depthBias, ...) and private caches (shadow map, position and influence buffers, receiver masks, droppedLightCount). SceneView draws on a render thread (#393) and hands it the same Shadows instance the app holds. Nothing synchronizes the two sides.

- The app changes settings on the main thread while Shadows.prepare reads them on the render thread. ShadowsDemo does this every frame (shadowRenderer.intensity, .softness, .color).
- prepare writes droppedLightCount and the caches on the render thread; droppedLightCount is public and read on the main thread.

Expected: changing shadow settings, or reading droppedLightCount, while a view renders is not a data race.

Found by the swift-concurrency-pro review (#476).

- `2026-11-17T07:05:50Z`: Fixed: the settings and droppedLightCount are now behind a lock, and prepare takes one copy of the settings per frame. The caches (shadow map, position and influence buffers, receiver masks) are still used without a lock by the thread that draws; two views sharing one Shadows object is #481. Test settingsCanChangeWhileAFrameIsPrepared: the race is on plain values, so it only fails with --sanitize=thread (2 data races in Shadows.prepare before the fix, none after); in a normal run it passes either way.

---

## 479: Changing a PBR material in place while SceneView renders is a data race

+++
status: closed
priority: medium
kind: bug
labels: area:renderer, effort:m
milestone: PBR-Merged-Geometry
created: 2026-11-17T06:39:06Z
updated: 2026-11-20T06:32:53Z
closed: 2026-11-17T19:58:58Z
+++

PBRSceneMaterial and PBRMaterial are classes, and mesh entries in a Presentation share them with the live scene. SceneView draws on a render thread (#393), which reads material.uniforms, renderState and textureTransforms every frame. An app that changes them in place on the main thread (for example material.pbrMaterial.uniforms.roughnessFactor = x) races that read. ScenePresenter's documentation says so, but there is no other way to change one parameter of a PBR material than to build a new material and replace the node's content, which rebuilds the PBR model.

PBRMaterialRenderer has the same problem: environment, environmentIntensity and exposure are public vars read on the render thread, and its caches (cachedModels, fadedMaterials, transmission targets) are written there with no lock.

Blinn-Phong, toon and shader materials are structs, copied into the snapshot, and do not have this problem.

The keynote's Glass and PBR Extensions slide controls did this; they now replace the material instead.

Expected: a supported, race-free way to change PBR material parameters and renderer settings while a view renders.

Found by the swift-concurrency-pro review (#476).

\- `2026-11-17T07:09:43Z`: Partly fixed. PBRMaterialRenderer's settings (environment, environmentIntensity, exposure) are now behind a lock, with a test (pbrRendererSettingsCanChangeWhileAFrameIsLit: 2 data races under --sanitize=thread before, none after). Its caches are still used unlocked by the drawing thread (#481).

Punting the material half: it needs a design decision that crosses into MetalSprocketsPBR.

What I found:
- The library does this itself: glTF material animation (GLTFSceneGraph.swift, Property.gltfMaterial) writes material.uniforms on the editing thread every frame while the render thread reads it.
- MetalSprocketsPBR already has the per-frame route for material values: PBRPose.materialUniforms, read by pose.uniforms(of:). SceneSprockets does not fill it; PBRNodeLayout.pose passes only world matrices.
- For merged geometry, MetalSprocketsPBR uses the prebuilt material buffer unless pose.materialUniforms is not empty or there are overrides (PBRMergedGeometry.materials). So an in-place uniforms change after the model is built may not show at all on that path. Not verified in a running view.
- Filling pose.materialUniforms for every PBR material every frame would be race-free, but turns off that fast path and copies every material's uniforms each frame. Filling it only for changed materials needs to know what changed, and writes go straight to PBRMaterial.uniforms, a public var in the other package, so SceneSprockets cannot see them.
- isBlended, isTransmissive, renderState and textureTransforms are also read live on the render thread, and the first two decide which pass a primitive is in, which is fixed when the model is built.

Question: which way should live material changes go?
(a) The editing thread captures changed uniforms each frame into the Presentation and the PBR renderer passes them as pose.materialUniforms (needs a way to mark a material changed, for example an update method on PBRSceneMaterial that apps and the glTF animation use instead of writing pbrMaterial.uniforms), or
(b) PBRMaterial itself becomes safe to change (a lock or versioned values in MetalSprocketsPBR).

- `2026-11-17T18:35:26Z`: Auto-fixer run (M002): re-checked, still punting. Unblocker: pick (a) per-frame captured materialUniforms via an update method on PBRSceneMaterial, or (b) make PBRMaterial thread-safe in MetalSprocketsPBR.
- `2026-11-17T19:05:44Z`: Question 1 (decision): Should live PBR material changes go through an update method that copies changed uniforms each frame (rather than making PBRMaterial thread-safe in MetalSprocketsPBR)? Recommended: Yes, update method
- `2026-11-17T19:07:52Z`: Answer 1: Make thread-safe in dep lib. File issue.
- `2026-11-17T19:17:21Z`: Per answer to Q1: PBRMaterial will be made thread-safe in MetalSprocketsPBR. Filed MetalSprocketsPBR#36. Blocked until that lands; then switch glTF material animation and docs over and close this.
- `2026-11-17T19:36:22Z`: MetalSprocketsPBR#36 fixed in 0.2.6 (PBRMaterial immutable; use PBRPose.materialUniforms or with(uniforms:...) + MaterialOverrides). Not adopted yet: 0.2.6 breaks MetalSprocketsGLTF 0.1.0 (GLTFMaterialResource.swift:47 assigns the now-let textureTransforms), so SceneSprockets cannot resolve to it until MetalSprocketsGLTF is updated and released. Still blocked.
- `2026-11-17T19:58:58Z`: Fixed on MetalSprocketsPBR 0.2.6 + MetalSprocketsGLTF 0.1.1. PBRSceneMaterial guards its PBRMaterial with a lock and exposes uniforms/renderState/textureTransforms setters that swap in an immutable copy. PBRMaterialRenderer reads each entry's material once per frame and draws a replaced material through MaterialOverrides (rebuilds only if canOverride fails). glTF material animation goes through one shared PBRSceneMaterial per asset material. Tests: pbrMaterialChangesShowOnTheNextFrame (fails before the renderer change: stays red), pbrMaterialCanChangeWhileAFrameReadsIt (TSan clean).

---

## 480: SceneParticleSystem.runtime() is used on the editing thread while the render thread simulates

+++
status: closed
priority: medium
kind: bug
labels: area:renderer, effort:m
milestone: Performance
created: 2026-11-17T06:39:06Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-17T07:17:15Z
+++

SceneParticleSystem.runtime() is public and returns the GPU runtime that the render thread simulates and draws. The lock inside only covers fetching it. BurningFox (keynote Mesh Emitters slide) calls it on the main thread every frame and then sets emitter.isEmitting and emitter.mesh, and calls EmitterMesh.setDeformedPositions, while SceneView's render thread runs runtime.simulate and runtime.render on the same emitters.

Also, renderRuntime reads storedRuntime without the lock that runtime() takes when it creates it.

There is no editing-side way to turn single emitters on and off or to give an emitter a mesh, so a demo that needs either has to reach into the runtime.

Related: #474 (fox particles did not start reliably).

Found by the swift-concurrency-pro review (#476).

- `2026-11-17T07:17:15Z`: Fixed. SceneParticleSystem has two editing-side calls, setEmitting(_:forEmitterAt:) and setEmitterMesh(_:deformedPositions:offset:stride:). Their values travel with each frame and the render thread applies them under its lock, every frame, so they also hold when a new description rebuilds the emitters (the loss behind #474). renderRuntime now takes the lock. BurningFox uses the new calls and no longer touches the runtime. Test emitterStateIsSetFromTheEditingSide; it could not compile before, because the API did not exist. Not run under the thread sanitizer with a live view. runtime() is still public and still belongs to the render side.

---

## 481: Two views that render the same scene, or share a renderer object, race on shared caches

+++
status: closed
priority: low
kind: bug
labels: area:renderer, effort:l
milestone: Rendering
created: 2026-11-17T06:39:06Z
updated: 2026-11-23T02:56:20Z
closed: 2026-11-23T02:56:20Z
+++

Each SceneView has its own render thread, and a visionOS immersive space has another (#392). When two of them draw the same scene graph, or share renderer objects, at the same time, these are written from two threads with no synchronization:

- Per-node GPU deformation buffers (each renderer picks the output slot from its own submission index, so both can write the same buffer in one frame).
- PBRMaterialRenderer's and Shadows' caches, when one instance is given to both views.
- Ambient occlusion targets and the particle scene-depth texture, which are shared process-wide by size.

Locks alone do not fix it: two command buffers would still write one resource in the same frame. Supporting it needs per-view storage reachable from the render context. The demo avoids the case by blanking its window while the immersive space is open.

Found by the concurrency review (#476).

Decided (2026-11-23): support two views drawing one scene at once with per-view storage, or document it as unsupported? Decision: document as unsupported.

---

## 482: Transaction.Recorder and ArchiveContext are @unchecked Sendable with no synchronization

+++
status: closed
priority: low
kind: bug
labels: area:scenegraph, effort:s
milestone: Performance
created: 2026-11-17T06:39:06Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-17T13:33:58Z
+++

Both types have mutable properties and no lock; each is safe only by a rule in a comment.

- SceneGraph.Transaction.Recorder is a task-local value. A Task created inside Transaction.animate's body inherits it. If that task changes a node later, while any transaction is active, it appends to the old recorder from another thread, and the change is recorded but never animated.
- ArchiveContext is public and documented as 'one write or read, on one thread'. Nothing enforces it for material and mesh coders that receive it.

Found by the swift-concurrency-pro review (#476).

- `2026-11-17T13:33:58Z`: Fixed. Transaction.Recorder records only on the thread that runs the transaction's body and only until the animation starts; its state is behind a lock. A Task started in the body (it inherits the task-local recorder) no longer has its changes reset and re-animated by the transaction: they apply at once. Test transactionRecorderIsSafeFromATaskStartedInItsBody: before the fix it failed its expectation, and --sanitize=thread reported races in recordTransform. ArchiveContext keeps its one-thread rule (it is Sendable only because coders carry it in user info); debug builds now assert it in warn and addFile. No test for that assertion: it would trap the test process.

---

## 483: Demo and tutorial app targets build in Swift 5 language mode

+++
status: closed
priority: low
kind: task
labels: area:build, effort:xs
milestone: Performance
created: 2026-11-17T06:39:06Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-17T14:19:03Z
+++

SceneSprocketsDemo.xcodeproj and SceneSprocketTutorials.xcodeproj set SWIFT_VERSION = 5.0 (with SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor). The packages and SceneSprocketsComposer build in Swift 6 mode. In Swift 5 mode, data-race diagnostics in the app targets' own code are warnings at most, so the tutorials that users copy from are not checked the way the rest of the repo is.

Found by the swift-concurrency-pro review (#476).

- `2026-11-17T14:19:03Z`: Fixed. Both app targets' shared xcconfigs now set SWIFT_VERSION = 6.0 (they keep SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor). Both build with no errors: SceneSprocketsDemo, and SceneSprocketTutorials with -skipMacroValidation, because Xcode wants the MetalSprockets macro package approved again after it changed (unrelated to this change; approve it once in Xcode). No test: build setting only.

---

## 484: ComposerDocument never removes its undo notification observers

+++
status: closed
priority: low
kind: bug
labels: area:composer, effort:xs
milestone: Performance
created: 2026-11-17T06:39:06Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-17T13:23:00Z
+++

ComposerDocument.attach adds three NotificationCenter block observers (undo group closed, undo, redo) and stores the tokens in undoObservers, but nothing removes them. The blocks capture self weakly, so they do nothing after the document goes away, but each opened document leaves three observers registered for the life of the app, and each runs on every undo notification from any document.

Found by the swift-concurrency-pro review (#476).

- `2026-11-17T13:23:00Z`: Fixed. New NotificationObservers holds block observers and removes them when it is freed or replaced. ComposerDocument and DisplayFrameRate (4 observers per EditorModel, the same leak) use it. Test observersAreRemovedWithTheirOwner covers the helper. No failing test first for the document itself: its blocks capture self weakly, so a leaked observer has no effect a test can see.

---

## 485: SceneView's body depends on every node's transform when the view has no free camera

+++
status: closed
priority: medium
kind: enhancement
labels: area:ui, effort:m
milestone: Performance
created: 2026-11-17T06:52:28Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-17T07:31:27Z
+++

SceneView.body reads viewpoint (Sources/SceneSprockets/UI/SceneView.swift, in the CameraControlModifier target and in onChange(of: cameraMatrix ?? viewpoint.matrix)). viewpoint calls sceneGraph.bounds and sceneGraph.cameraNodes(). Both read every node's transform, so the body's observation tracking includes every node.

The reads are skipped once cameraMatrix and orbitTarget are set, which is the case with camera control or an external camera matrix. Without either (a scene drawn through its own camera node, like the keynote), the body evaluates viewpoint on every pass.

Verified with withObservationTracking: reading sceneGraph.bounds or sceneGraph.cameraNodes() and then moving any node fires the change handler. sceneGraph.statistics does the same (the statistics overlay). Not measured: how often the body runs in a running app. From how Observation works, it is invalidated whenever any node moves, which in an animated scene is every frame, and each pass walks the scene for bounds and cameras on the main thread.

Related: with sceneFrameTiming(true), SceneView stores the statistics in its own @State every frame, which also re-evaluates the whole body every frame.

Expected: SceneView's body does not re-run because a node moved.

Found by the SwiftUI review (#475).

- `2026-11-17T07:31:27Z`: Fixed. SceneView.body no longer calls viewpoint: the camera-control target falls back to zero until onAppear sets it, and the controlled camera matrix is synced from onChange(of: cameraMatrix) and, while the user has not moved the camera, from each step when the viewpoint itself moved. Frame timing is kept in an object read only by a small overlay view, so showing it no longer re-evaluates the body every frame. Test bodyDoesNotDependOnNodes evaluates the body under withObservationTracking and moves a node: it fired before the fix both without and with camera control (wider than this issue said: with camera control the body read the viewpoint until the user first moved the camera), and does not fire now. Not checked in a live window: camera control and the initial camera after this change.

---

## 486: Looking up the selected node walks the whole scene on every read

+++
status: closed
priority: medium
kind: enhancement
labels: area:composer, effort:s
milestone: Performance
created: 2026-11-17T06:52:28Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-17T07:24:48Z
+++

There is no way to get a node from its ID, so code that keeps a selection as an ID finds the node with sceneGraph.nodesWithWorldTransforms(includeHidden: true).first { ... }. That visits every node and computes every world transform, and in a view body it makes the view depend on every node's transform.

- Composer: EditorModel.selectedNode and selectedNodes (EditorModel.swift). InspectorProperties.swift reads selectedNode in about 15 properties (label, visible, active, locked, transform, light, ...), so one pass of the inspector walks the scene once per field. ComposerCommands reads it for the Scene menu.
- Demo: DemoScene.selectedNode (Demo.swift) and DemoInspectorView.selectedNode. With a node selected in an animated demo, the whole inspector form depends on every node's transform.

EditorModel already avoids this trap elsewhere (containsShownLight, #223).

Expected: getting the selected node costs the same for a scene of 10 nodes and of 10,000, and does not make a view depend on unrelated nodes.

Found by the SwiftUI review (#475).

- `2026-11-17T07:24:48Z`: Fixed. New SceneGraph.node(withID:) returns a node of the graph from its ID without walking the scene or reading node properties. EditorModel.selectedNode, DemoScene.selectedNode and the demo inspector use it. EditorModel.selectedNodes finds the nodes by ID; with more than one selected it still walks the hierarchy for tree order, without computing transforms, and stops when all are found. Tests: nodeIsFoundByID, lookupByIDDoesNotObserveOtherNodes, and selectedNodeIgnoresOtherNodesMoving in the Composer. Not measured before and after; dragFrameCosts reports selectedNodes at 0.044 ms for 3 of 500 nodes now.

---

## 487: BlinnPhongMaterialRenderer made in a view body gets a new cache each pass and never compares equal

+++
status: closed
priority: low
kind: bug
labels: area:renderer, effort:s
milestone: Performance
created: 2026-11-17T06:52:28Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-17T13:39:43Z
+++

BlinnPhongMaterialRenderer's documentation says 'Copies share one cache, so a SwiftUI view can re-create the renderer each update.' That holds for copies of one value, but not for the pattern every tutorial uses:

SceneView(sceneGraph, renderers: [BlinnPhongMaterialRenderer()])

Each body pass calls init, which makes a new BatchPlanCache, and == compares the cache by identity. So:
- the batch plan cache is thrown away whenever the parent's body runs;
- the new SceneView never equals the old one, so .equatable() on it has no effect.

Seen in: all five tutorials and their DocC code files, TreeAppreciatorView (which also passes a changing ambientLightColor), and two code panels in the keynote.

Expected: either the inline pattern keeps its cache and compares equal, or the documentation and tutorials show keeping the renderer in @State (as PBRMaterialRenderer's documentation says).

Found by the SwiftUI review (#475).

- `2026-11-17T13:39:43Z`: Fixed. BlinnPhongMaterialRenderer's == compares only ambientLightColor, not the cache's identity. So SceneView(sceneGraph, renderers: [BlinnPhongMaterialRenderer()]) made again in a body compares equal, .equatable() skips the update, and the view keeps drawing with the renderer (and cache) it has. Test inlineBlinnPhongRenderersCompareEqual failed before. changesMakeThemUnequal asserted the old behavior (a new renderer made the view unequal); it now uses a renderer with another ambient color. Not changed: when SceneView is not equal for another reason, the new renderer still starts with an empty cache.

---

## 488: Composer: changing one material value re-evaluates the whole material section

+++
status: closed
priority: low
kind: enhancement
labels: area:composer, effort:m
milestone: Performance
created: 2026-11-17T06:52:28Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-17T14:17:09Z
+++

MaterialSectionView builds a material's whole inspector section in one body, through five helper functions that return some View (blinnPhongFields, sourceRow, pbrFields, pbrGroup, scalarRow). Helper functions do not make their own update boundary, so dragging one slider re-evaluates every row of the section: for a PBR material that is every scalar, color and toggle in PBRParameters, each rebuilding its binding.

pbrGroup also filters PBRParameters.scalars, .colors and .toggles by group inside three ForEach initializers, for every group, on every pass.

Not measured.

Expected: editing one value updates that row.

Found by the SwiftUI review (#475).

- `2026-11-17T14:17:09Z`: Done, not measured. MaterialSectionView's five helper functions are now views (BlinnPhongFieldsView, BlinnPhongSourceRow, PBRFieldsView, PBRGroupView, PBRScalarRow), each taking only the values it shows, so SwiftUI can skip rows whose inputs did not change. Each group's scalars, colors and toggles come from lists made once (PBRParameters.scalars(in:) and the like) instead of three filters per group per pass; test parameterGroupsHoldEveryParameterOnce. Caveat: every row's binding reads the material through the model, which observes all content changes, so I do not know how many rows still update per edit. Checking that needs Instruments' SwiftUI template while dragging a slider.

---

## 489: Views build their model in init, so it is built again every time the view is initialized

+++
status: closed
priority: low
kind: bug
labels: area:composer, effort:s
milestone: Performance
created: 2026-11-17T06:52:28Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-17T13:45:38Z
+++

ComposerView.init and QuickLookPreviewView.init create an EditorModel and pass it to State(initialValue:). SwiftUI keeps only the first one, but init runs each time the parent makes the view again, and each run does the full work: EditorModel.init computes sceneGraph.bounds twice, makes the renderers, Shadows, a SelectionOutline and a DisplayFrameRate, which adds four NotificationCenter observers that are never removed; ComposerView then applies the saved editor state to the throwaway model.

SceneDemoView.init has the same shape with demo.make(), which builds the whole demo scene (for the keynote: 36 slides, model files, a video player, a physics world, and it publishes slide 1 to the shared presenter notes). Today its parents are stateless wrapper views, so it should run once per demo; nothing enforces that.

Not measured: how often DocumentGroup re-runs the editor closure.

Expected: the model is built once per document or demo.

Found by the SwiftUI review (#475).

- `2026-11-17T13:45:38Z`: Fixed. ComposerView, QuickLookPreviewView and SceneDemoView keep a LazyState in @State and build their model (EditorModel, or the demo's scene and delegate) the first time the body runs. The rest of each view moved into an inner view (ComposerEditorView, SceneDemoContentView) that takes the built model. Tests: lazyStateBuildsItsValueOnce, composerViewInitBuildsNoModel, sceneDemoViewInitBuildsNoScene. The two init tests could not compile before (new properties). LazyState is copied in the Composer and demo packages, which do not share a target. Not checked in the running apps.

---

## 490: Composer: a cancelled drag in the scene tree leaves a node that the next text drop moves

+++
status: closed
priority: low
kind: bug
labels: area:composer, effort:s
milestone: Performance
created: 2026-11-17T06:52:28Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-17T13:46:38Z
+++

SceneTreeView drags a row by putting the node in EditorModel.draggedNode and using the node's display name (a String) as the drag payload. The drop handler takes any String and moves model.draggedNode. draggedNode is cleared only by a drop on a row.

Steps (from the code; not run):
1. Start dragging a row and cancel the drag, or drop it outside the tree.
2. Drag any text onto a tree row, for example from another app.

Expected: nothing moves.
Actual, from the code: the node from step 1 is moved to the row.

Found by the SwiftUI review (#475).

- `2026-11-17T13:46:38Z`: Fixed. Each tree drag carries a unique payload (scenesprockets-node:<UUID>), and EditorModel.dropTreeItems(_:onto:) moves the dragged node only when the dropped strings contain that payload. Other text, or a drop after a cancelled drag, moves nothing. Test dropOfOtherTextMovesNothing could not compile before (new API). The drop still accepts any String type, so dropping other text onto the tree is accepted by SwiftUI and then ignored. Not checked in the running app.

---

## 491: Composer: material preset and color edits that fail are ignored silently

+++
status: closed
priority: low
kind: bug
labels: area:composer, effort:xs
milestone: Performance
created: 2026-11-17T06:52:28Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-17T13:25:00Z
+++

User actions call editMaterials with try? and drop the error:
- MaterialSectionView: the Presets menu buttons.
- EditorModel.setBaseColor (MultipleSelectionSectionView.swift), used by the multiple-selection color picker.

When the edit throws, nothing changes and nothing tells the user.

Found by the SwiftUI review (#475).

- `2026-11-17T13:25:00Z`: Fixed. EditorModel.reportingMaterialEditErrors(_:_:) runs a material edit and stores a failure in materialEditError; the node inspector shows it as an alert. All user-facing material edits use it: the Presets menu, the multiple-selection color, and the material type, Blinn-Phong, PBR uniforms and double-sided inspector fields (the last four were also try?). Tests: failedMaterialEditIsReported, materialEditsStillApply. Not checked: the alert in a running app; I found no way to make a real material build fail on demand.

---

## 492: Tree Appreciator overlay ignores Dynamic Type and has no accessibility labels

+++
status: closed
priority: low
kind: enhancement
labels: area:demo, effort:s
milestone: Performance
created: 2026-11-17T06:52:28Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-17T14:15:06Z
+++

TreeAppreciatorView:
- Six fixed font sizes (.system(size: 17/18/28/32/54, design: .serif)), so text does not follow the user's text size. The view already sets .fontDesign(.serif) at the root.
- The progress dots in the HUD are plain circles: VoiceOver gets no 'found 3 of 5'.
- The intro, caption and end card move and scale with no Reduce Motion alternative.
- 19 hard-coded padding and spacing values.

Found by the SwiftUI review (#475).

- `2026-11-17T14:15:06Z`: Fixed. The six fixed font sizes now use @ScaledMetric, so they keep their size at the default text size and follow Dynamic Type; the pill font is a ViewModifier and the pill button's label a small view so they can hold one. The progress dots are one accessibility element labelled 'N of M differences found'. With Reduce Motion on, the dots and buttons do not scale and the end card fades instead of sliding in. Left as they are: the hard-coded padding (pills, card), which are the design idioms the house rules allow. No test: view-only change; the demo package and app build. Not checked in the running app (the Tree Appreciator is not in the CLI's renderable catalog).

---

## 493: View sections written as computed properties or functions instead of View types

+++
status: closed
priority: low
kind: task
labels: area:ui, effort:m
milestone: Performance
created: 2026-11-17T06:52:28Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-17T14:21:03Z
+++

House rule (swiftui-house-rules, swiftui-specialist structure): a fragment with its own inputs or behavior, or one used twice, is a View struct, because a computed property or helper function shares its parent's update boundary. Remaining cases:

- TreeAppreciatorView: treeView(side:), hud, captionView, buttons, intro, endCard. Any score or caption change re-evaluates both SceneViews.
- SceneTreeView: visibilityButton(_:), lockButton(_:), built with an image-only label.
- SceneNodeRowView.row (used twice).
- AssistantPanelView.missingCredentials (used twice). The same file also holds ComposerAssistant and its system prompt.
- SceneDemoView.sceneContent.

MaterialSectionView is #488.

Found by the SwiftUI review (#475).

- `2026-11-17T14:21:03Z`: Done for every case the issue listed: TreeAppreciatorView's six sections are views (TreeSceneView, TreeHUD, TreeCaption, TreeButtonBar, TreeIntroCard, TreeEndCard), each with its own scaled sizes; SceneTreeView's eye and lock buttons are views and now use Button(_:systemImage:) with .labelStyle(.iconOnly); SceneNodeRowView's row, AssistantPanelView's sign-in placeholder and SceneDemoView's scene content are views. No test: structure only. The demo app, demo package and Composer build; Composer tests pass. Not checked in the running apps.

---

## 494: Order-independent transparency

+++
status: closed
priority: low
kind: feature
labels: area:renderer, effort:l
milestone: Rendering-2
created: 2026-11-17T14:09:41Z
updated: 2026-11-23T03:54:43Z
closed: 2026-11-23T03:54:43Z
+++

Transparent draws are sorted back to front and alpha-blended, so intersecting or interleaved transparent surfaces blend in the wrong order. There is no order-independent transparency. (Moved from SceneSprocketsAddOns #47.) Related: #539, #399.

Weighted blended OIT is a practical start: two extra targets (rgba16Float accumulation, r8/r16 revealage), every transparent fragment shader writing weighted outputs, and a composite pass. Additive, multiply and screen blend modes do not fit and stay sorted.

Decided (2026-11-23):
- Replace sorting or opt in? Decision: an opt-in scene setting; sorted blending stays the default.
- Which renderers first? Decision: PBR and Blinn-Phong; shader materials later through a helper.

---

## 495: Contact shadows

+++
status: closed
priority: low
kind: feature
labels: area:renderer, effort:m
milestone: Rendering-2
created: 2026-11-17T14:09:41Z
updated: 2026-11-23T03:25:52Z
closed: 2026-11-23T03:25:52Z
+++

There are no contact shadows: the small-scale shadows that shadow maps miss. (Moved from SceneSprocketsAddOns #52.)

A contact shadow is a screen-space march from each pixel toward a light through scene depth (not in stereo, #382). Blinn-Phong, PBR and shadow-sampling shader materials apply shadows in their own shaders, so the result must reach Lighting::shadow as a visibility texture computed before the scene pass, not just darken finished color in the shadow-mask pass. Cost scales with the number of lights marched.

Decided (2026-11-23):
- Which lights? Decision: the brightest directional light only, with an Environment setting (length, thickness, strength).
- Reuse the ambient-occlusion depth pre-pass and bind a contact-visibility texture like the AO texture? Decision: yes.

---

## 496: Temporal anti-aliasing

+++
status: open
priority: low
kind: feature
labels: area:renderer, effort:l
milestone: Rendering-2
depends: 510
created: 2026-11-17T14:09:41Z
updated: 2026-11-23T03:54:58Z
+++

There is no temporal anti-aliasing to stabilize geometry, specular highlights and fine detail; MSAA is the only anti-aliasing. (Moved from SceneSprocketsAddOns #53.)

TAA needs a sub-pixel jitter on every renderer's projection, per-pixel motion vectors for skinned, morphed, instanced and moving meshes (#510), a history target per view, and a resolve pass with neighborhood clamping. It works best on linear HDR color before tone mapping (#399). Depends on #510.

- `2026-11-23T14:15:53Z`: We would use MetalFX for this?
- `2026-11-23T14:17:28Z`: Related: #662 (MetalFX spatial in MetalSprocketsAddOns).

---

## 497: Light cookies / IES

+++
status: open
priority: low
kind: feature
labels: area:renderer, effort:m, subtask, lighting
milestone: Lighting-and-GI
created: 2026-11-17T14:09:41Z
updated: 2026-11-23T02:14:51Z
+++

Lights cannot project patterns (cookies) or use measured distributions (IES profiles). (Moved from SceneSprocketsAddOns #57.)

LightingLight has no texture slot; the only lighting texture every renderer binds is the shadow-map array. Both features need a texture reaching Lighting::sample in Blinn-Phong, PBR and shader materials. IES also needs an LM-63 parser. Related: #86 (IES lights), #557 (glTF EXT_lights_ies).

Decided (2026-11-23):
- Binding? Decision: one shared 'lightTextures' 2D array (e.g. 256x256; IES profiles resampled into it); LightingLight gets cookieLayer and iesLayer (-1 for none); Light gets cookie and ies properties.
- IES here or under #86? Decision: cookies here, IES under #86 using the same array.

- `2026-11-23T03:26:18Z`: Question 1 (design): Light is a Codable, Equatable, Sendable value, so it cannot hold an MTLTexture cookie. Where should the cookie live? Recommended: A node feature, Node.lightCookie (texture plus world size for directional lights), packed into the shared lightTextures array by the renderer; archived as PNG data in the scene archive
- `2026-11-23T03:26:19Z`: Question 2 (decision): LightingLight has only its direction, and its padding has room for just cookieLayer and iesLayer, so a spot cookie's roll around the light axis is not known in the shader. Derive the cookie's up from world +Y (rolling the light node does not rotate the cookie), or add a per-light orientation buffer bound to every renderer? Recommended: Add a small per-light buffer (cookie view-projection per light) bound alongside lights, so roll works and directional cookies get their size

---

## 498: Transmission / refraction

+++
status: closed
priority: low
kind: feature
labels: area:renderer, effort:l
created: 2026-11-17T14:09:41Z
updated: 2026-11-22T17:28:34Z
closed: 2026-11-22T17:28:34Z
+++

Glass, liquids, transparent solids. (Moved from SceneSprocketsAddOns #60.)

- `2026-11-22T17:28:34Z`: Already implemented (issue predates the work; moved from SceneSprocketsAddOns): PBR materials support KHR_materials_transmission, volume (thickness, attenuation distance/color), IOR and dispersion, refracting a transmission pre-pass of the opaque scene that includes other renderers' content (#327). Covered by Tests/SceneSprocketsTests/TransmissionTests.swift, MetalSprocketsPBRTests RenderTests (glassShowsWhatIsBehindIt, transmission pass tests) and MetalSprocketsGLTFTests VolumeScatterTests; 18 matching tests pass. Blinn-Phong and ShaderMaterial have no transmission, by design: use PBRSceneMaterial for glass.

---

## 499: Alpha masking, alpha blending, and double-sided materials

+++
status: closed
priority: low
kind: task
labels: area:renderer, effort:m
milestone: Correctness
created: 2026-11-17T14:09:41Z
updated: 2026-11-20T06:32:00Z
closed: 2026-11-17T18:25:50Z
+++

Alpha masking, alpha blending, and double-sided materials are not all handled correctly. (Moved from SceneSprocketsAddOns #62.)

- `2026-11-17T18:10:56Z`: Audited: PBR alpha modes and doubleSided (MetalSprocketsPBR PBRDrawPlan: cull none for doubleSided, back-face pre-pass for transmissive), Blinn-Phong transparency (front/back two-pass for cullMode none), ShaderMaterial blending, and the shadow pass. Found one concrete defect, filed as #541: shadow casters ignore alpha, so masked and transparent materials cast solid shadows. Punting the rest: the issue names no specific failure for blending or double-sided. Unblocker: a scene or asset that renders wrong, or a list of the cases that should be checked.
- `2026-11-17T18:25:50Z`: Closing: audit found no blending or double-sided defects beyond #541 (shadows ignore alpha) and the Blinn-Phong back-face lighting fixed in #500.

---

## 500: Normal mapping, tangent generation, and mirrored UVs

+++
status: closed
priority: low
kind: task
labels: area:renderer, effort:m
milestone: Correctness
created: 2026-11-17T14:09:41Z
updated: 2026-11-20T06:32:00Z
closed: 2026-11-17T18:22:22Z
+++

Normal mapping, tangent generation, and mirrored UVs need correct handling. (Moved from SceneSprocketsAddOns #63.)

- `2026-11-17T18:22:22Z`: Audited: Flatten transforms tangents with the linear matrix and flips w under mirroring; Blinn-Phong builds its tangent frame from screen-space derivatives (handles mirrored UVs, no tangent attribute needed); MetalSprocketsPBR uses vertex tangents with a derivative fallback. Fixed: Blinn-Phong lit back faces of two-sided materials with the front normal, so they went dark when seen from behind. The fragment shader now flips the normal for back faces, and materialDraw always sets the winding (it fell back to Metal's clockwise default without culling, which would invert front_facing). Test: backFacesOfTwoSidedMaterialsAreLit (fails before fix for the flipped cases).

---

## 501: HDR rendering, exposure, tone mapping, and color-space correctness

+++
status: closed
priority: low
kind: task
labels: area:renderer, effort:l
milestone: Rendering
created: 2026-11-17T14:09:41Z
updated: 2026-11-20T06:32:25Z
closed: 2026-11-18T23:41:34Z
+++

HDR rendering, exposure, tone mapping, and color-space correctness. (Moved from SceneSprocketsAddOns #64.)

- `2026-11-17T17:51:39Z`: Related: #45 (HDR and tone mapping left there).

---

## 502: Shadow bias, cascade transitions, and shadow filtering

+++
status: closed
priority: low
kind: task
labels: area:renderer, effort:m
milestone: Correctness
created: 2026-11-17T14:09:41Z
updated: 2026-11-20T06:32:00Z
closed: 2026-11-17T18:25:50Z
+++

Shadow bias, cascade transitions, and shadow filtering. (Moved from SceneSprocketsAddOns #65.)

- `2026-11-17T18:22:43Z`: Audited: shadow bias (depthBias, slope scale scaled by PCF softness per #366, orthographic texel depth offset), PCF filtering in sliceShadow (box kernel, outside-map and outside-depth-range return lit), and multi-slice point-light shadows. No concrete defect found. There are no cascades yet (tracked in #88), so cascade transitions cannot be checked. Punting. Unblocker: a scene showing acne, peter-panning or filtering artifacts, or decide this waits for #88 and depends on it.
- `2026-11-17T18:25:50Z`: Closing: audit found no bias or filtering defects. Cascade transitions moved to #88.

---

## 503: MSAA resolve behavior with transparency and alpha-to-coverage

+++
status: closed
priority: low
kind: task
labels: area:renderer, effort:m
milestone: Correctness
created: 2026-11-17T14:09:41Z
updated: 2026-11-20T06:32:00Z
closed: 2026-11-17T18:26:19Z
+++

MSAA resolve behavior, including transparency and alpha-to-coverage. (Moved from SceneSprocketsAddOns #66.)

- `2026-11-17T18:22:58Z`: Audited: SceneView and SceneGraphElement have no MSAA path (the only resolve handling is the soft-particle guard in SceneGraphRenderer that skips when a resolve texture exists, and AO/selection passes that clear resolve targets). With no multisampling, MSAA resolve and alpha-to-coverage behavior cannot be checked. Punting; now depends on #95 (which tracks adding MSAA). Unblocker: land MSAA in #95, then this becomes the verification pass.
- `2026-11-17T18:26:19Z`: Closing: there is no MSAA yet. Verification moved to #95.

---

## 504: Texture mipmapping, anisotropic filtering, and compressed formats

+++
status: closed
priority: low
kind: task
labels: area:renderer, effort:m
milestone: Correctness
created: 2026-11-17T14:09:41Z
updated: 2026-11-20T06:32:00Z
closed: 2026-11-17T18:27:51Z
+++

Texture mipmapping, anisotropic filtering, and compressed texture formats. (Moved from SceneSprocketsAddOns #67.)

- `2026-11-17T18:23:23Z`: Audited: image textures load with generateMipmaps (MaterialTexture, ModelIOSceneGraph) and the default samplers use linear mip filtering; archives keep all mip levels for raw/compressed (.bin, BC/ASTC block layouts) and regenerate mips for PNG. Found no broken behavior. Gap: no sampler anywhere sets maxAnisotropy (Blinn-Phong default sampler, ModelIOSceneGraph, MetalSprocketsPBR PBRMaterial/PBRRenderer, MetalSprocketsGLTF), so surfaces at grazing angles blur. Punting because turning it on is a quality/performance default across three packages. Unblocker: decide the default (e.g. 8 or 16) and whether it should be a renderer setting.
- `2026-11-17T18:27:52Z`: Closing for now: mipmaps and compressed formats work; only anisotropic filtering is missing, which mainly shows on large ground textures at grazing angles. Reopen if it bites (e.g. terrain in M005-Big-World).

---

## 505: Instancing, frustum culling, and depth prepasses

+++
status: closed
priority: low
kind: task
labels: area:renderer, effort:l, subtask, bounds
milestone: Performance
created: 2026-11-17T14:09:41Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-17T19:17:22Z
+++

Instancing, frustum culling, and depth prepasses where beneficial. (Moved from SceneSprocketsAddOns #68.)

- `2026-11-17T18:59:32Z`: Auto-fixer (M002): punting. Frustum culling exists (Renderer/Culling.swift, used by renderers) and automatic instancing exists (Blinn-Phong InstanceBatch; explicit API is #135). What's left is an opaque depth prepass for overdraw, but 'where beneficial' gives no measurable target. Unblocker: name a scene/benchmark and metric where a depth prepass should win, or close this as covered by #135/#337/#520.
- `2026-11-17T19:05:44Z`: Question 1 (decision): Close this as covered by existing culling, implicit instancing, #135, #337 and #520? Recommended: Yes
- `2026-11-17T19:09:11Z`: Answer 1: Yes
- `2026-11-17T19:17:22Z`: Closing per Q1 answer: covered by existing frustum culling (Renderer/Culling.swift) and automatic instancing, plus #135 (explicit instancing), #337 / #543 (bounds hierarchy) and #520 (occlusion culling).

---

## 506: Image-based lighting (IBL)

+++
status: closed
priority: low
kind: feature
labels: area:renderer, effort:m, subtask, lighting
milestone: Rendering
created: 2026-11-17T14:09:41Z
updated: 2026-11-20T06:32:25Z
closed: 2026-11-19T03:24:03Z
+++

Good-looking materials without placing lights. Complexity: low–medium. (Moved from SceneSprocketsAddOns #69.)

- `2026-11-19T03:24:03Z`: Done by #552: the PBR scene renderer does image-based lighting from LightingEnvironment (SceneGraph.Environment.map; default .studio). Blinn-Phong has no IBL.

---

## 507: Automatic environment lighting

+++
status: open
priority: low
kind: feature
labels: area:renderer, effort:s, subtask, lighting
milestone: Rendering
created: 2026-11-17T14:09:41Z
updated: 2026-11-20T06:32:25Z
+++

Scenes need sensible default illumination. (Moved from SceneSprocketsAddOns #70.)

Already there: PBR falls back to LightingEnvironment.studio without an environment map, sceneDefaultLighting adds a camera light when there are no lights, and Blinn-Phong has a fixed ambient color. What is missing: the image-based light does not follow the visible background, so PBR reflections and ambient light do not match the sky.

Open question: is that what this issue means? Proposed: without an environment map, build one from the background (SkyGradient, or a uniform color), and give Blinn-Phong an ambient term from the same source.

---

## 508: Automatic exposure

+++
status: closed
priority: low
kind: feature
labels: area:renderer, effort:m
milestone: Rendering
created: 2026-11-17T14:09:42Z
updated: 2026-11-21T01:54:03Z
closed: 2026-11-21T01:54:03Z
+++

Avoid manually tuning brightness for every scene. Complexity: low–medium. (Moved from SceneSprocketsAddOns #76.)

- `2026-11-21T01:54:03Z`: AutoExposure (targetLuminance, adaptationSpeed, range) via SceneView.sceneAutoExposure(_:) and SceneGraphElement(autoExposure:). A compute pass meters the finished frame (geometric mean luminance of a 32x32 grid, background skipped) after the post passes; the result is read back when its frame slot comes round and moves the exposure, which multiplies Environment.exposure. Metering is after tone mapping in the LDR target (there is no HDR buffer), so it converges more slowly on very bright scenes.

---

## 509: Area lights / LTC

+++
status: closed
priority: low
kind: feature
labels: area:renderer, effort:l, subtask, lighting
milestone: Lighting-and-GI
created: 2026-11-17T14:09:42Z
updated: 2026-11-23T04:07:37Z
closed: 2026-11-23T04:07:37Z
+++

There are no area lights for softer, more natural light from large sources. (Moved from SceneSprocketsAddOns #77.) Related: #86.

LTC needs a new Light.Kind with a size (rectangle or disk), LightingLight carrying it, the two 64x64 LTC lookup tables (Heitz et al.), a PBR shader path integrating over the polygon, an approximation for Blinn-Phong and shader materials, and archive support. Soft shadows sized by the light are a separate problem.

Decided (2026-11-23):
- Shapes first? Decision: rectangle only.
- Add the LTC tables (MIT-licensed reference data) as a generated Metal header? Decision: yes.
- First version without shadows and PBR only? Decision: yes.

---

## 510: Renderer does not expose normal, velocity, or G-buffer targets

+++
status: closed
priority: low
kind: feature
labels: area:renderer, effort:l
milestone: Rendering-2
created: 2026-11-17T14:09:42Z
updated: 2026-11-23T13:47:59Z
closed: 2026-11-23T13:47:59Z
+++

Effects such as SSR, SSGI, motion blur, decals and contact shadows need per-pixel normals, motion vectors or other G-buffer data. The renderer does not produce or expose them. Blocks #496 (TAA), #398 (SSR) and motion blur (#399).

The opaque pass writes one color target plus depth. Normals and velocity need extra attachments in every renderer's opaque pipelines (Blinn-Phong, PBR, shader materials, particles, sky). Velocity also needs each draw's previous-frame model matrix (and joint matrices and morph weights) and the previous view-projection, kept across frames.

Decided (2026-11-23):
- Which targets first? Decision: view-space normals and screen-space velocity only.
- Always on, or only when requested? Decision: requested per frame through the frame plan, off by default.
- May shader materials leave the new targets unwritten? Decision: yes; a helper writes them for shaders that want correct values.

- `2026-11-23T04:07:57Z`: Design option found while starting: instead of adding attachments to every renderer's opaque pipelines, a core-owned G-buffer pre-pass (like the ambient-occlusion depth pre-pass) could draw every opaque MeshEntry with one shader that writes view-space normals and velocity, using a per-node cache of last frame's world transforms and the previous view-projection. Pros: no change to Blinn-Phong/PBR/ShaderMaterial pipelines or the PBR DrawList, one place to keep previous transforms. Cons: one more geometry pass; material normal maps and alpha cutouts are ignored; renderers that draw their own geometry (SDF, terrain, voxels, point clouds) are missing unless they opt in; skinned and morphed meshes get object motion only.
- `2026-11-23T04:07:57Z`: Question 1 (design): Should normals and velocity come from a core G-buffer pre-pass over the opaque mesh entries (see the comment), rather than extra attachments in every renderer's opaque pipelines? Recommended: Yes, a pre-pass first: far smaller blast radius; renderers can add in-pipeline output later where accuracy matters
- `2026-11-23T13:34:27Z`: Answer 1: Yes

---

## 511: No copy of scene color before transparent objects are drawn

+++
status: open
priority: low
kind: feature
labels: area:renderer, effort:s
milestone: Rendering-2
created: 2026-11-17T14:09:42Z
updated: 2026-11-20T06:33:14Z
+++

Refraction, transmission and screen-space effects need the opaque scene color as a texture. The renderer does not provide one. Opaque and transparent entries draw in one scene pass; the only scene-color texture is PBR's own transmission pre-pass.

Open questions:
- How? (a) Split the scene pass after opaque draws and copy color (one extra store and load, a problem with multisampled targets), or (b) a pre-pass rendering every renderer's opaque entries into a texture, as PBR transmission does? Proposed: (a), only when a visible material reads scene color; move PBR transmission onto it later.

Decided (2026-11-23): a material asks with SceneMaterial.readsSceneColor; renderers get RenderContext.sceneColor; ShaderMaterial gets an automatic sceneColor parameter.

---

## 512: No extension points for injecting render passes or lighting terms

+++
status: closed
priority: low
kind: feature
labels: area:renderer, effort:l, subtask, lighting
milestone: Lighting-and-GI
created: 2026-11-17T14:09:42Z
updated: 2026-11-23T04:14:39Z
closed: 2026-11-23T04:14:39Z
+++

Add-on packages cannot insert passes at defined stages (after opaque, before transparent, post-process) or contribute indirect lighting (probes, lightmaps) to built-in materials. Passes are ordered by SceneFramePlan; the only app hook is decorations, drawn with the scene.

Decided (2026-11-23):
- Split into (a) pass hooks at fixed stages and (b) lighting terms for built-in materials, doing (a) first? Decision: yes.
- Pass hook API? Decision: SceneGraphElement and SceneView take [RenderStage: (RenderContext, targets) -> AnyElement?] with afterOpaque, beforeTransparent, afterTransparent and postProcess.
- Lighting terms? Decision: a fixed indirect-light input (an irradiance texture or SH buffer per draw) that probes (#532) and lightmaps fill, not shader code injection.

- `2026-11-23T04:14:39Z`: Part (a), pass hooks, done. Part (b), lighting terms, split to #643.

---

## 513: No deferred rendering path

+++
status: open
priority: low
kind: feature
labels: area:renderer, effort:xl
milestone: GPU-Driven
created: 2026-11-17T14:09:59Z
updated: 2026-11-23T02:11:51Z
+++

The renderer is forward-only. There is no deferred path that writes a G-buffer (albedo, normal, roughness/metalness, depth) and shades in a separate pass. Related: #510.

---

## 514: No deferred or clustered lighting for many lights

+++
status: open
priority: low
kind: feature
labels: area:renderer, effort:xl, subtask, lighting
milestone: GPU-Driven
created: 2026-11-17T14:09:59Z
updated: 2026-11-23T02:11:51Z
+++

Lighting cost scales with lights × objects in the forward pass. Clustered light culling is done (#519, shown on the keynote's Many Lights slide, #611); deferred lighting with light volumes is not.

---

## 515: Demo package unit tests take over 3 minutes

+++
status: closed
priority: medium
kind: task
labels: area:demo, area:testing, effort:m
milestone: Performance
created: 2026-11-17T14:10:26Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-17T18:59:01Z
+++

Running the SceneSprocketsDemoSupport tests (xcb test in Examples/SceneSprocketsDemo/Packages/SceneSprocketsDemoSupport, Debug) takes about 208 s wall clock for 27 tests. The other suites are fast:

| Suite | Wall clock (xcb test) | Swift Testing run time |
|---|---|---|
| SceneSprockets (root) | 12 s | 2.3 s for 387 tests |
| SceneSprocketsComposerSupport | 13 s | 2.1 s for 59 tests |
| SceneSprocketsDemoSupport | 208 s | 200 s for 27 tests |

Measured on an Apple silicon Mac, Xcode 27.2, Debug, 2026-11-17. The demo tests are @MainActor, so they run one at a time; per-test durations in the output overlap and are not useful.

Where the time goes (measured with temporary timing code):
- Building a KeynoteDemo takes about 12.5 s. Its 36 slides take about 12.6 s together: most take 0.3 to 0.7 s each, and the Debug Views slide 3.6 s because it builds a D20 die.
- Building a die's geometry (DiceGeometry, per kind: mesh, number mask, normal map) takes about 2.8 s per kind. The six kinds take about 17 s. They are cached for the life of the process, so this is paid once per test run, by the first test that shows the Physics slide or builds the dice demo.
- A die material takes about 0.13 to 0.18 s per kind and style.
- The test suite builds a new KeynoteDemo many times: 4 tests call KeynoteDemo() directly, 8 go through keynoteShowing(_:), 5 golden-image cases render the keynote, and demoBuildsUpdatesAndRenders and demoParametersHaveDefaults build every catalog demo, including the keynote.
- keynoteSlidePickerSwitchesInstantly alone takes about 28 s: 12.5 s to build the keynote and 16 s for one update that shows the Physics slide, almost all of it building the six dice.

Not measured: how much of this is Debug-only (unoptimized Swift loops over pixels and vertices) and how long a Release build of the tests takes.

- `2026-11-17T18:59:01Z`: Demo tests now ~90 s (from 306-341 s measured this run). Equal SceneGraph.Shape values share one cached MetalMesh (titles were rebuilt every KeynoteDemo build); dice normal map blur uses vImage and pointer loops (dice test 32 s -> 7 s). First KeynoteDemo build is still ~12 s; remaining time is slide building repeated across tests.

---

## 516: No GPU-driven rendering

+++
status: open
priority: low
kind: feature
labels: area:renderer, effort:xl
milestone: GPU-Driven
created: 2026-11-17T14:12:10Z
updated: 2026-11-23T02:11:51Z
+++

Draw selection, culling, and draw arguments are produced on the CPU. GPU-driven rendering would do this with compute and indirect commands.

Related: #544 (indirect drawing umbrella), #517, #518, #520, #521, #522, #523, #525.

---

## 517: Draws are not encoded with indirect command buffers

+++
status: blocked
priority: medium
kind: feature
labels: area:renderer, effort:l, subtask, indirect-drawing
milestone: GPU-Driven
created: 2026-11-17T14:12:10Z
updated: 2026-11-23T13:36:40Z
+++

Draw commands are encoded on the CPU each frame. Indirect command buffers would let them be encoded once, or on the GPU. Part of #544.

State:

- MetalSprockets has indirect draws and indirect command buffers (MetalSprockets#575, #576, in 0.3.3).
- Commands in one indirect command buffer cannot bind textures per draw, so a renderer needs bindless materials first. PBR has them; Blinn-Phong has argument-buffer materials since #546.
- Merged geometry is not required, but whether PBR keeps it decides how commands get their vertex data (#545).
- A workable shape: encode PBR's DrawList rows into an ICB once per structure revision and execute it each frame. ICB commands inherit cull mode and winding from the Draw, so rows split into one range per (cullMode, winding). Encoding into an ICB every frame would save nothing; DrawList is already 0.7 ms slower than merged sets on CarConcept (#583).

Decided (2026-11-23):
- Where does ICB encoding live? Decision: in MetalSprockets' DrawList (a 'cache commands until rows change' option, new release), adopted by PBR first.
- What finishes this issue? Decision: identical images plus a benchmark showing CPU encode time no worse than today; GPU-driven culling stays in #520.

- `2026-11-23T02:52:14Z`: Question 1 (decision): The decided design puts ICB caching in MetalSprockets' DrawList and needs a new MetalSprockets release. May I implement it in ../MetalSprockets, commit there, and tag/push a release (0.3.4) so SceneSprockets can require it? Recommended: Yes: implement in MetalSprockets, you push and tag; then adopt in PBR here
- `2026-11-23T13:34:39Z`: Answer 1: File issues only
- `2026-11-23T13:36:40Z`: Filed upstream as MetalSprockets#604 (ICB command caching in DrawList); this issue waits on it and on a release.

---

## 518: No mesh shading

+++
status: open
priority: low
kind: feature
labels: area:renderer, effort:xl
milestone: GPU-Driven
created: 2026-11-17T14:12:10Z
updated: 2026-11-23T02:14:51Z
+++

Object and mesh shaders are not used for geometry amplification, culling, or LOD. Related: #544 (GPU-written draw arguments would feed it too).

---

## 519: No clustered Forward+ light assignment

+++
status: closed
priority: low
kind: feature
labels: area:renderer, effort:l, subtask, lighting
created: 2026-11-17T14:12:10Z
updated: 2026-11-22T18:03:06Z
closed: 2026-11-22T18:03:06Z
+++

Every lit fragment loops over every light in the frame; lights are not assigned to screen or view-space clusters. Lights are shared by all renderers through MetalSprocketsLighting (#547), so a cluster grid built there could serve every renderer. No demo scene has enough lights to measure the benefit. Related: #514.

- `2026-11-19T01:50:43Z`: Question 2 (decision): Build clustered light assignment in MetalSprocketsLighting (a compute pass producing per-cluster light lists that every renderer reads), measured with a many-lights demo scene? Recommended: Yes
- `2026-11-20T05:59:25Z`: Answer 2: Yes
- `2026-11-22T18:03:06Z`: Implemented as decided (Q2): LightingClusters (MetalSprocketsLighting) + LightClusters::assign_lights compute pass, run by SceneGraphElement before the scene pass when there are >= 16 direct lights (lightClustering(.automatic/.on/.off)). Blinn-Phong and PBR loop over the fragment's cluster (Lighting::lightList). Tests: clustered vs unclustered images match for both renderers (and fail when the assignment is broken), category-masked batches drop the clusters. Many Lights demo added. Benchmark (256 lights, 1920x1080, M5 Max): Blinn-Phong 5.2 -> 2.3 ms, PBR 10.0 -> 3.7 ms. Not covered: stereo frames, category-masked batches and shader materials still loop over every light.

---

## 520: No GPU-driven occlusion culling

+++
status: blocked
priority: low
kind: feature
labels: area:renderer, effort:l, subtask, bounds, indirect-drawing
milestone: GPU-Driven
created: 2026-11-17T14:12:10Z
updated: 2026-11-23T02:25:52Z
+++

Hidden objects are still drawn: there is no depth pyramid (Hi-Z: a mip chain of the depth buffer, each level keeping the farthest depth of the level below) and compute pass to cull them. A GPU culling result only saves work if the GPU also issues the draws (indirect draws, #517); otherwise visibility would be read back to the CPU a frame late. PBR draws go through MetalSprockets DrawList (#582), so indirect drawing would replace those lists. Part of #543 and #544.

Decided: wait for #517 (indirect draws); no interim one-frame-late CPU readback.

---

## 521: GPU particles do not use indirect draws

+++
status: closed
priority: low
kind: feature
labels: area:renderer, effort:l, subtask, indirect-drawing
created: 2026-11-17T14:12:10Z
updated: 2026-11-22T18:03:30Z
closed: 2026-11-22T18:03:30Z
+++

Particle simulation and draw counts are not driven by compute and indirect draws. The particle code lives in MetalSprocketsParticles, not here; MetalSprockets now has indirect draws (MetalSprockets#575, #576). Part of #544.

- `2026-11-17T19:05:45Z`: Question 1 (decision): Move this issue to the MetalSprocketsParticles tracker? Recommended: Yes
- `2026-11-20T05:59:32Z`: Answer 1: Yes
- `2026-11-22T18:03:30Z`: Moved to MetalSprocketsParticles#247 (decided in Q1).

---

## 522: No GPU LOD selection

+++
status: blocked
priority: low
kind: feature
labels: area:renderer, effort:l, subtask, indirect-drawing
milestone: GPU-Driven
depends: 545
created: 2026-11-17T14:12:10Z
updated: 2026-11-23T02:25:52Z
+++

Mesh detail is chosen on the CPU (Node.levelsOfDetail, by camera distance), not on the GPU. Choosing it on the GPU only helps if the GPU also issues the draws (#517); how draws are fed depends on #545. Part of #544. Blocked on #517 and #545.

---

## 523: No visibility buffer rendering

+++
status: open
priority: low
kind: feature
labels: area:renderer, effort:xl
milestone: GPU-Driven
created: 2026-11-17T14:12:10Z
updated: 2026-11-23T02:11:51Z
+++

There is no path that writes primitive IDs and evaluates materials afterwards with compute.

---

## 524: No tile-based deferred shading

+++
status: open
priority: low
kind: feature
labels: area:renderer, effort:xl
milestone: GPU-Driven
created: 2026-11-17T14:12:10Z
updated: 2026-11-23T02:11:51Z
+++

Lighting is not done in tile memory with imageblocks / tile shaders. Related: #513.

---

## 525: No GPU render graph execution

+++
status: open
priority: low
kind: feature
labels: area:renderer, effort:xl
milestone: GPU-Driven
created: 2026-11-17T14:12:10Z
updated: 2026-11-23T02:11:51Z
+++

Workload scheduling and dependencies are not driven on the GPU with indirect dispatch and GPU synchronization.

---

## 526: No code-based way to write custom material shaders (ShaderGraph DSL)

+++
status: open
priority: low
kind: feature
labels: area:materials, effort:l
milestone: Assets-and-Materials
created: 2026-11-17T14:23:29Z
updated: 2026-11-23T02:14:51Z
+++

Custom materials can't be written as composable Swift expressions that build a shader.

Prior art in ~/Projects:
- MetalSprocketsShaderGraph/Packages/MetalSprocketsShaderGraphSupport: typed Node<T> expression DSL (`color * sin(time)`) compiled to a stitched MTLFunction via graph.makeFunction.
- Copy in MetalSprocketsExamples/.../ExamplesShaderGraph.
- MetalSprocketsParticles stitched modules (Documentation/Modules.md).

Related: #85 (shader modifiers), #527 (node editor). Prior art elsewhere: RealityKit Shader Graph, three.js TSL, Babylon Node Material.

The package is at ~/Projects/MetalSprockets/MetalSprocketsShaderGraph/Packages/MetalSprocketsShaderGraphSupport: Node<T> and ShaderGraph.makeFunction(_:node:) returning an MTLFunction. Using it for scene materials needs a material whose fragment function is the stitched graph (ShaderMaterial could take it), and a defined set of graph inputs (position, normal, UV, time, camera, lights) and outputs.

Decided (2026-11-23):
- Depend on the ShaderGraph package or copy the DSL here? Decision: depend on it, in a new SceneSprocketsShaderGraph target so the core does not.
- Final color or surface inputs? Decision: surface inputs (base color, roughness, metallic, normal, emission) shaded by PBR, with an unlit color output as the first step.

- `2026-11-23T04:14:55Z`: Question 1 (decision): MetalSprocketsShaderGraphSupport is a nested package inside the MetalSprocketsShaderGraph app repo (no URL SceneSprockets can depend on) and it depends on SwiftNodeEditor from a private Tailscale git host. How should SceneSprocketsShaderGraph depend on it? Recommended: Move the DSL (Node<T>, ShaderGraph.makeFunction, no node-editor UI) into its own public package (e.g. github.com/schwa/MetalSprocketsShaderGraph at the repo root, editor UI split out), release it, then depend on that

---

## 527: No visual node-graph editor for materials (ShaderGraph node graph)

+++
status: open
priority: low
kind: feature
labels: area:materials, effort:xl
milestone: Assets-and-Materials
depends: 526
created: 2026-11-17T14:23:29Z
updated: 2026-11-23T02:14:51Z
+++

There is no visual node-based editor for building materials.

Prior art in ~/Projects:
- MetalSprockets/MetalSprocketsShaderGraph: PoC app combining SwiftNodeEditor UI with the ShaderGraph stitching backend; node palette, graph editor, live preview.
- Current/SwiftNodeEditor: node graph editor UI library.

Related: #526 (ShaderGraph DSL), #85 (shader modifiers).

---

## 528: No MaterialX material support

+++
status: closed
priority: low
kind: feature
labels: area:materials, effort:l
created: 2026-11-17T14:27:02Z
updated: 2026-11-22T18:08:14Z
closed: 2026-11-22T18:08:14Z
+++

SceneSprockets can't load or render MaterialX (.mtlx) materials. Assets authored with MaterialX (Substance, GPUOpen MaterialX Library, ambientCG, OpenUSD pipelines) have to be converted by hand to the existing PBR or Blinn-Phong materials.

Expected: a MaterialX material can be loaded and attached to mesh nodes like the other SceneMaterial types, at least for standard_surface / UsdPreviewSurface, and later for node graphs.

References:
- https://materialx.org
- https://github.com/AcademySoftwareFoundation/MaterialX

- `2026-11-22T18:08:14Z`: MaterialXDocument (SceneSprocketsPBR) loads standard_surface and UsdPreviewSurface materials into PBRSceneMaterial: constants and image textures (direct, via nodegraph outputs, behind normalmap), fileprefix, metalness+roughness images packed into one texture, warnings for what is skipped. Tests cover constants, textured inputs through a nodegraph, UsdPreviewSurface, an unevaluated node and an unsupported shader. Node graphs and other shaders: #609. Not tested against real-world .mtlx libraries (none available offline).

---

## 529: Metalballs Demo -> SDF Demo

+++
status: closed
priority: low
kind: task
labels: area:demo, effort:s
created: 2026-11-17T17:11:50Z
updated: 2026-11-22T17:34:45Z
closed: 2026-11-22T17:34:45Z
+++

- `2026-11-22T17:34:45Z`: The standalone Metaballs demo is now 'Signed Distance Fields' (SDFDemo, catalog id 'sdf') with a Scene choice: Metaballs (smooth union, as before), Carved (smooth subtraction of a moving sphere from a rounded box), Lens (smooth intersection of two spheres) and Chain (capsules joined smoothly). The keynote's Metaballs slide is unchanged.

---

## 530: No reflection probes

+++
status: open
priority: low
kind: feature
labels: effort:l, area:renderer
milestone: Lighting-and-GI
depends: 532
created: 2026-11-17T17:55:39Z
updated: 2026-11-23T04:15:04Z
+++

There are no local cubemap reflections with parallax correction and probe blending; specular image-based light is one global environment per scene. (Moved from SceneSprocketsAddOns#49.) Related: #532, #506.

Needs probe nodes with an influence box, a cubemap capture per probe (there is no render-to-texture camera path yet, the same gap as #531 and #532), prefiltering with the existing LightingEnvironment code, and a parallax-corrected, blended lookup in the PBR shader.

Decided (2026-11-23):
- One probe feature for both reflections and irradiance (#532)? Decision: yes.
- Capture on request or every N frames? Decision: on request at first.
- Per-object probe selection (blending at most two) at first? Decision: yes.

---

## 531: No planar reflections

+++
status: closed
priority: low
kind: feature
labels: effort:m, area:renderer
milestone: Lighting-and-GI
created: 2026-11-17T17:55:39Z
updated: 2026-11-23T03:37:27Z
closed: 2026-11-23T03:37:27Z
+++

Mirrors, polished floors and water surfaces cannot show planar reflections. (Moved from SceneSprocketsAddOns#50.) Related: #530.

There is no render-to-texture camera path yet. Each reflective plane means one more full scene pass per frame from the mirrored camera, with an oblique near plane, into a texture the surface samples in screen space, blended by Fresnel and roughness.

Decided (2026-11-23):
- How is a reflective plane declared? Decision: a PlanarReflector node feature; the node's material samples the reflection.
- Which renderers first? Decision: PBR only.
- One reflective plane per frame (the most visible, with a resolution scale) at first? Decision: yes.

---

## 532: No ambient or irradiance probes

+++
status: closed
priority: low
kind: feature
labels: effort:m, area:renderer
milestone: Lighting-and-GI
created: 2026-11-17T17:55:39Z
updated: 2026-11-23T14:01:52Z
closed: 2026-11-23T14:01:52Z
+++

Objects do not receive indirect lighting appropriate to their location: indirect light is global (one image-based environment plus summed ambient light nodes, #602). (Moved from SceneSprocketsAddOns#71.) Related: #530, #533.

Needs probes placed in the scene, a way to fill them (capture a cubemap per probe and project to spherical harmonics, which needs the render-to-texture path #531 also lacks), and a lookup that blends the nearest probes.

Decided (2026-11-23):
- Fill probes how? Decision: capture at runtime on request; store the spherical harmonics in the archive.
- Individual probe nodes or a grid volume? Decision: a grid volume node.
- Per-object lookup at first? Decision: yes.
- Which renderers? Decision: PBR and Blinn-Phong, through RenderContext like ambient light.

- `2026-11-23T03:37:47Z`: Question 1 (decision): Capture renders 6 cube faces per probe on request. Is it acceptable that the first version captures only the opaque scene and background (no shadows, transparency or particles), like the planar reflection pass (#531)? Recommended: Yes
- `2026-11-23T03:37:51Z`: Per-object values cannot reach shaders like ambient light does today: ambient light is one color per batch, and renderBatches groups many objects (PBR instancing) into one draw. Options: (a) per-object L0 (one ambient color) by splitting batches per probe value: no shader changes, loses up/down direction, more draws; (b) per-draw L1 spherical harmonics (4 float3) in PBR instance data and Blinn-Phong per-draw uniforms, evaluated with the normal: keeps direction, changes both renderers' instance layouts.
- `2026-11-23T03:37:52Z`: Question 2 (design): Should per-object probe light reach shaders as per-draw L1 spherical harmonics in instance data (option b in the comment) rather than a per-object ambient color by splitting batches (option a)? Recommended: Yes, per-draw L1 SH; directional sky/ground light is the point of probes
- `2026-11-23T13:35:13Z`: Answer 1: Yes - but file follow ups as needed
- `2026-11-23T13:35:22Z`: Answer 2: Sure

---

## 533: No dynamic indirect illumination (light probes / DDGI)

+++
status: open
priority: low
kind: feature
labels: effort:xl, area:renderer, subtask, lighting
milestone: Lighting-and-GI
created: 2026-11-17T17:55:39Z
updated: 2026-11-23T02:14:51Z
+++

No dynamic indirect lighting or color bleeding. (Moved from SceneSprocketsAddOns#72.) Related: #532.

---

## 534: No screen-space global illumination

+++
status: blocked
priority: low
kind: feature
labels: effort:l, area:renderer
milestone: Lighting-and-GI
created: 2026-11-17T17:55:39Z
updated: 2026-11-23T02:25:52Z
+++

No approximate bounced light from visible surfaces. (Moved from SceneSprocketsAddOns#73.)

Blocked on #510: SSGI samples the lit color and normals of nearby pixels. It also wants linear HDR color (#399), and without a temporal filter (#496) it is too noisy.

---

## 535: No lightmaps

+++
status: open
priority: low
kind: feature
labels: effort:l, area:renderer, subtask, lighting
milestone: Lighting-and-GI
depends: 643
created: 2026-11-17T17:55:39Z
updated: 2026-11-23T04:31:55Z
+++

Static scenes cannot use precomputed indirect lighting (lightmaps). (Moved from SceneSprocketsAddOns#74.) Related: #536 (baking), #512 (indirect-light input).

PBR meshes carry a second UV set (glTF TEXCOORD_1); Blinn-Phong meshes do not. A lightmap is a texture sampled with the second UVs that replaces or adds to the environment's diffuse light.

Decided (2026-11-23):
- Material property or per-node texture? Decision: per-node, since lightmaps are unique per object while materials are shared.
- Replace or add to the environment's diffuse light? Decision: replace; specular still comes from the environment.

---

## 536: No light baking

+++
status: open
priority: low
kind: feature
labels: effort:xl, area:renderer, subtask, lighting
milestone: Lighting-and-GI
created: 2026-11-17T17:55:39Z
updated: 2026-11-23T02:14:51Z
+++

Lighting for static environments cannot be generated automatically. (Moved from SceneSprocketsAddOns#75.) Related: #535.

---

## 537: No parallax occlusion mapping

+++
status: closed
priority: low
kind: feature
labels: effort:s, area:renderer
created: 2026-11-17T17:55:39Z
updated: 2026-11-22T16:44:26Z
closed: 2026-11-22T16:44:26Z
+++

Surfaces cannot show apparent depth without extra geometry. (Moved from SceneSprocketsAddOns#58.)

- `2026-11-22T16:44:26Z`: BlinnPhongSceneMaterial.heightMap + parallaxDepth: parallax occlusion mapping in the fragment shader (ray-marched in a derivative-based tangent frame, so meshes need no tangents); every texture sample uses the shifted coordinate. Archived.

---

## 538: No subsurface scattering

+++
status: closed
priority: low
kind: feature
labels: effort:l, area:renderer
milestone: Lighting-and-GI
created: 2026-11-17T17:55:40Z
updated: 2026-11-23T04:36:38Z
closed: 2026-11-23T04:36:38Z
+++

Skin, wax, marble and other thick translucent materials cannot scatter light below the surface: lighting does not soften across the lit side. (Moved from SceneSprocketsAddOns#59.)

PBR already has KHR_materials_diffuse_transmission (thin surfaces such as leaves) and KHR_materials_volume_scatter. Blinn-Phong has neither.

Decided (2026-11-23):
- Shader-only approximation (wrapped diffuse tinted by a subsurface color, with strength and radius on PBR materials) rather than screen-space diffusion? Decision: yes; screen-space later if needed.
- Do thin surfaces count as covered by diffuse transmission, so this is only about thick materials? Decision: yes.

---

## 539: No stochastic transparency

+++
status: closed
priority: low
kind: feature
labels: effort:m, area:renderer
milestone: Rendering-2
created: 2026-11-17T17:55:40Z
updated: 2026-11-23T03:45:31Z
closed: 2026-11-23T03:45:31Z
+++

Hair, foliage and dense overlapping transparent surfaces need order-independent transparency; there is no stochastic transparency. (Moved from SceneSprocketsAddOns#61.) Related: #494 (weighted blended OIT, the other approach).

PBR mask materials already draw in the opaque pass with alpha to coverage under MSAA (#600). Stochastic transparency could reuse it: depth-written, alpha turned into hashed sample coverage. Without TAA it is noisy at 1x and quantized to 5 levels at 4x MSAA.

Decided (2026-11-23):
- How does a material opt in? Decision: a per-material BlendMode.stochastic plus a PBRMaterial property.
- Acceptable without TAA? Decision: yes; document that it looks best at 4x MSAA.
- Do this before #494? Decision: yes; it is smaller.

---

## 540: No volumetric fog

+++
status: closed
priority: low
kind: feature
labels: effort:l, area:renderer
created: 2026-11-17T17:55:40Z
updated: 2026-11-22T18:17:00Z
closed: 2026-11-22T18:17:00Z
+++

Fog does not scatter light through participating media. (Moved from SceneSprocketsAddOns#56.)

- `2026-11-22T18:17:00Z`: SceneGraph.Fog.scattering: single-scattering raymarch in the fog pass (fog_scatter_compute) with extinction, Henyey-Greenstein phase, per-light shadows from the scene's shadow map (with a lookup that treats air beyond the shadow map's far plane as behind the casters), jittered steps, background rays to maximumDistance. Tests: beam brightens only rays through the light cone, transmittance matches exp(-density * distance), an occluder's shadow darkens the beam. Shadows demo toggle. Not done: scattering is added after tone mapping (no HDR target, #399), no temporal filtering (#496), no height/noise density variation.

---

## 541: Alpha-masked and transparent materials cast fully opaque shadows

+++
status: closed
priority: low
kind: bug
labels: area:renderer, effort:l
milestone: Rendering
created: 2026-11-17T18:10:56Z
updated: 2026-11-20T06:32:25Z
closed: 2026-11-20T06:14:41Z
+++

Shadow casters are drawn as position-only geometry (Shadows.swift, caster(for:)), with no texture coordinates and no material alpha. So a PBR material with alphaMode MASK (foliage, fences) or BLEND, or a Blinn-Phong material with opacity < 1 or diffuse-texture alpha, casts a solid shadow of its whole mesh.

Repro:
1. Load a glTF with an alphaMode MASK material over a plane (for example the AlphaBlendModeTest sample) with a directional light that casts shadows.
2. Look at the shadow on the plane.

Expected: cut-out areas cast no shadow; transparent surfaces cast a lighter shadow or none.
Actual: the whole mesh casts a solid shadow.

Found while auditing #499.

- `2026-11-17T18:25:50Z`: Split out of #499 (closed).
- `2026-11-20T06:14:41Z`: Shadow casters now honour material alpha via ShadowCasterAlphaMaterial: Blinn-Phong opacity and diffuse texture alpha, PBR MASK (alphaCutoff) and BLEND (cutoff 0.5), and node opacity. Points below the cutoff cast no shadow; static and GPU-skinned casters both supported. Partial (lighter) shadows for transparent surfaces are not possible with a depth-only shadow map.

---

## 542: Umbrella: no shared lighting model across material renderers

+++
status: closed
priority: medium
kind: feature
labels: umbrella, area:renderer, effort:xl, lighting
milestone: Rendering
depends: 547
created: 2026-11-17T19:13:03Z
updated: 2026-11-20T06:32:25Z
closed: 2026-11-19T01:40:57Z
+++

Each material renderer has its own lighting: Blinn-Phong loops over the frame's lights in this repo, PBR lighting is in MetalSprocketsPBR, and toon, voxel and signed-distance lighting are in SceneSprocketsAddOns. There is no common light data layout, light list, or lighting entry point that all of them read.

Every lighting feature must therefore be built once per renderer and across several packages, and most lighting issues stall on that (for example #519: clustered light assignment needs agreement between three packages).

Affects: light types and parameters, environment and image-based lighting, light assignment for many lights, baked and indirect lighting, and lighting extension points.

Not included: shadows (#88, #299, #495, #541) and exposure/tone mapping (#501, #508), which are separate systems.

- `2026-11-18T18:56:37Z`: Design decided (per schwa): a new small lighting package on top of MetalSprockets, holding lights, shadow sampling, environment/IBL, per-frame lighting resources, ambient occlusion input, exposure and tone mapping. Renderers keep only their BRDFs. Breaking API changes are fine. Tracked as #547; the other sub-issues build on it.
- `2026-11-19T01:40:57Z`: The shared lighting model is done (#547). The remaining lighting work (#86, #497, #506, #507, #509, #512, #514, #519, #533, #535, #536) is new features, not part of the shared model; they keep the 'lighting' label and are no longer sub-issues here.

---

## 543: Umbrella: no bounds hierarchy for culling, hit testing and spatial queries

+++
status: open
priority: medium
kind: feature
labels: umbrella, area:scenegraph, effort:xl, bounds
milestone: Big-World
depends: 337, 505, 520, 383
created: 2026-11-17T19:13:08Z
updated: 2026-11-23T02:14:51Z
+++

SceneSprockets has no hierarchy of node bounds that follows scene changes. Every system that asks what a frustum, ray or region touches walks every node, and does its own bounds work:

- Frustum culling tests every mesh entry each frame (Renderer/Culling.swift).
- Hit testing walks every node, then every triangle.
- There is no query for nodes in a box or sphere, or nearest to a point.
- GPU occlusion culling has no node bounds on the GPU to test.
- visionOS immersive culling uses one camera.

The BVHs (per-mesh triangles and node bounds) go in a new BVH target in SceneSprockets (#337); no work in other repositories for now.

---

## 544: Umbrella: draws are never issued indirectly from GPU-written arguments

+++
status: open
priority: medium
kind: feature
labels: umbrella, area:renderer, effort:xl, indirect-drawing
milestone: GPU-Driven
depends: 517, 520, 521, 522
created: 2026-11-17T19:13:56Z
updated: 2026-11-23T02:11:51Z
+++

Every SceneSprockets draw is chosen and encoded on the CPU each frame. No renderer issues indirect draws or uses indirect command buffers, so the GPU cannot decide what to draw, how many instances, or which level of detail.

MetalSprockets now supports indirect draws (MetalSprockets#575) and indirect command buffers (MetalSprockets#576). PBR draws go through DrawList (#582), whose rows map to indirect draw commands.

Related: #516 No GPU-driven rendering (overlapping umbrella), #518 No mesh shading.

---

## 545: PBR issues opaque draws from merged sets that may not be needed

+++
status: closed
priority: medium
kind: task
labels: area:renderer, area:performance, effort:l, investigate, deferred
milestone: PBR-Merged-Geometry
depends: 572, 573
created: 2026-11-18T18:13:33Z
updated: 2026-11-20T06:32:53Z
closed: 2026-11-20T00:24:09Z
+++

MetalSprocketsPBR draws eligible opaque batches from merged sets (PBRMergedGeometry): one element issues one Metal draw per batch, using the asset's own vertex and index buffers. Meshes are not combined; batches keep their own draw calls and instancing. Each set copies its batches' instances, material uniforms and material textures into shared buffers at build time. The reason: MetalSprockets' per-frame cost grows with the number of elements, not Metal draw calls.

Costs:
- Two drawing paths, merged (static, skinned, transmissive opaque) and per-batch (blended, morphed, non-default render state), with different eligibility rules (PBRMergedGeometry.canMerge).
- Material changes after the build are not seen without overrides or a rebuild (#479).
- Animated materials and uniform overrides rebuild the whole set's uniform array every frame (#554); texture overrides build a new argument buffer for the set every frame.

The element overhead it avoids is tracked in MetalSprockets: MetalSprockets#476, #513, #519, #522.

Measurements and alternatives: RFCs/0001-pbr-performance.md. bench --no-merging (#572) compares the paths.

- `2026-11-19T03:52:54Z`: Question 1 (decision): Keep the merged path for now and revisit #545 after MetalSprockets' per-element costs drop (MetalSprockets#519 etc.), re-running bench --no-merging then? Recommended: Yes: keep merging; lower #545 to Medium, label deferred, and re-measure after MetalSprockets#519.
- `2026-11-19T03:58:37Z`: Related: #572 (bench --no-merging, used for the table above), #571 (NodePerformanceTest regression found in this benchmark).
- `2026-11-19T03:59:13Z`: RFC: RFCs/0001-pbr-performance.md (keep merging optional; alternative ways to cut per-draw cost).
- `2026-11-19T14:37:39Z`: Answer 1: yes
- `2026-11-19T14:37:55Z`: Decision (Q1): keep the merged path for now. Revisit when MetalSprockets' per-element cost drops (MetalSprockets#583, #519, #522): re-run bench --no-merging then.
- `2026-11-20T00:24:09Z`: Superseded by #582: there is no merged path any more; every batch draws through MetalSprockets DrawList.

---

## 546: Blinn-Phong binds every material texture as a separate slot on every draw

+++
status: closed
priority: medium
kind: enhancement
labels: area:renderer, area:performance, effort:m
created: 2026-11-18T18:18:22Z
updated: 2026-11-18T23:08:12Z
closed: 2026-11-18T23:08:12Z
+++

BlinnPhongMaterialRenderer binds the ambient, diffuse, specular, emission and normal textures, the ambient occlusion texture and the shadow map as separate parameters for each draw, every frame (BlinnPhongMaterialRenderer.swift:340-350). BlinnPhong.metal declares each as its own [[texture(n)]] slot.

PBR materials do not do this: MetalSprocketsPBR writes each material's textures into an argument buffer once (PBRMaterialResources), and draws find them by index.

Effects:
- Per-draw CPU binding cost for every Blinn-Phong batch.
- Blinn-Phong draws cannot be encoded into indirect command buffers, because those commands cannot bind textures (#517, #544).
- Blinn-Phong and PBR keep materials in two different ways (#542).

Depends on: MetalSprockets#579 (no persistent argument buffers).

---

## 547: No shared lighting package: lights, shadows and environment are defined separately in each renderer

+++
status: closed
priority: medium
kind: feature
labels: area:renderer, effort:xl, lighting, subtask
milestone: Rendering
depends: 548, 549, 550, 551
created: 2026-11-18T18:56:33Z
updated: 2026-11-20T06:32:25Z
closed: 2026-11-19T01:11:06Z
+++

Lighting inputs are defined several times across packages:

- Lights: PBRLight (MetalSprocketsPBR), BlinnPhongLight and ShaderMaterialLight (SceneSprockets) are near-identical structs; Voxel, SignedDistance and Toon shaders (SceneSprocketsAddOns) read PBRLight.
- Shadow sampling: PBRShadowUniforms and BlinnPhongShadowUniforms are near twins, each with its own filtering code.
- Environment and image-based lighting: PBREnvironment, the IBL prefilter and BRDF lookup shaders live in MetalSprocketsPBR; add-on renderers reach into PBR for them; Blinn-Phong has only an ambient color.
- Per-frame lighting bindings: the PBRFrameResources argument buffer exists only for PBR and outside shaders that copy its layout.
- Screen-space ambient occlusion input, exposure and tone mapping are applied differently per renderer.

Every lighting feature must be built once per renderer and package.

## Proposed design (per schwa)

A new small package on top of MetalSprockets, used by MetalSprocketsPBR, SceneSprockets and SceneSprocketsAddOns. Breaking API changes in those packages are acceptable.

In the package:
- One light type, light list, attenuation and spot-cone functions.
- One shadow-map layout, shadow uniforms, sampler and filtering function. Rendering shadow maps stays in SceneSprockets (Shadows), writing the shared format.
- Environment and IBL: environment maps, prefiltering, BRDF lookup, rotation and intensity (moved from MetalSprocketsPBR).
- Per-frame lighting resources as one argument buffer (generalized PBRFrameResources).
- Ambient occlusion input, exposure and tone mapping (#501, #508).
- Later: many-light assignment (#514, #519), light cookies, IES and area lights (#497, #509), reflection probes.

Stays in each renderer: its BRDF (PBR, Blinn-Phong, toon, shader materials), which consumes the shared light, shadow and environment terms. This is the lighting-term extension point of #512.

Part of #542.

- `2026-11-18T19:26:02Z`: Adoption issues: SceneSprockets #548 (Blinn-Phong), #549 (shader materials), #550 (Shadows), #551 (SceneSprocketsPBR vs new PBR); SceneSprocketsAddOns#79 (voxel/SDF/toon); MetalSprocketsGLTF#197 (glTF lights).
- `2026-11-18T22:41:20Z`: Progress: MetalSprocketsLighting 0.0.4 now holds lights, shadow sampling, environment/IBL, tone mapping (LightingToneMapping, Lighting::toneMap), ambient occlusion input (LightingAmbientOcclusion, Lighting::screenOcclusion) and LightingFrameResources. PBR 0.4.0, GLTF 0.3.0, SceneSprockets and AddOns use them; #548-#551 done. Remaining: Blinn-Phong reading LightingFrameResources instead of per-slot shadow map and AO bindings (#546), and exposure/tone mapping for non-PBR renderers (#501, a visual change). Later items in the design (#514, #519, #497, #509, reflection probes) build on this.
- `2026-11-18T23:41:34Z`: Exposure and tone mapping now apply to every renderer from SceneGraph.Environment (#501, closed). Blinn-Phong uses LightingFrameResources and material argument buffers (#546, closed). The shared lighting package's planned contents are in place; remaining sub-issues of #542 (#514, #519, #497, #509, #506, #507, #533, #535, #536, #86, #512) build on it.
- `2026-11-19T01:11:06Z`: Done: MetalSprocketsLighting provides lights, shadow sampling, environment/IBL, LightingFrameResources, ambient occlusion input, exposure and tone mapping, used by PBR, Blinn-Phong, shader materials, toon, voxel and SDF renderers (#548-#551, #546, #501). Follow-ups: Blinn-Phong/toon do not sample the environment (#506); LightingRoomEnvironment not yet built on visionOS; toon outlines skip tone mapping (SceneSprocketsAddOns#80).

---

## 548: Blinn-Phong defines its own lights, falloff and shadow sampling instead of MetalSprocketsLighting's

+++
status: closed
priority: medium
kind: enhancement
labels: area:renderer, lighting, subtask, effort:m
created: 2026-11-18T19:25:50Z
updated: 2026-11-18T19:53:41Z
closed: 2026-11-18T19:53:41Z
+++

Blinn-Phong has its own BlinnPhongLight and BlinnPhongShadowUniforms (BlinnPhong.h) and its own range falloff, spot cone and PCF code (BlinnPhongLighting.h). MetalSprocketsLighting now provides LightingLight, LightingShadowUniforms, Lighting::sample and Lighting::shadow, which PBR uses.

Blinn-Phong's falloff differs from PBR's: falloff^2 / (d^2 + 1) with intensity premultiplied into color, versus KHR_lights_punctual's clamp(1 - (d/r)^4) / d^2 with a separate intensity. Per schwa, all renderers use the KHR model, so Blinn-Phong scenes will look different near lights; golden images and demo light intensities are affected.

Part of #547.

---

## 549: Shader materials define their own light type, falloff and shadow sampling

+++
status: closed
priority: medium
kind: enhancement
labels: area:renderer, lighting, subtask, effort:s
created: 2026-11-18T19:25:50Z
updated: 2026-11-18T19:53:41Z
closed: 2026-11-18T19:53:41Z
+++

ShaderMaterial.h has ShaderMaterialLight and ShaderMaterialLighting plus copies of the range falloff, spot cone and PCF code, separate from MetalSprocketsLighting's LightingLight, Lighting::sample and Lighting::shadow. Custom shader-material code written against ShaderMaterialLight would be affected by a change.

Same falloff difference as Blinn-Phong (#548): per schwa, the KHR_lights_punctual model applies to all renderers.

Part of #547.

---

## 550: Shadows writes renderer-specific shadow uniforms instead of LightingShadowUniforms

+++
status: closed
priority: medium
kind: enhancement
labels: area:renderer, lighting, subtask, effort:s
created: 2026-11-18T19:25:51Z
updated: 2026-11-18T19:53:41Z
closed: 2026-11-18T19:53:41Z
+++

Shadows / ShadowMap produce the shadow map and per-renderer uniforms (BlinnPhongShadowUniforms, PBR's former PBRShadowUniforms via PBRShadows, the shader-material and screen-space shadow-mask variants). MetalSprocketsLighting defines one LightingShadowUniforms layout and Lighting::shadow sampling that every renderer could read.

Rendering the shadow map stays in SceneSprockets.

Part of #547.

---

## 551: SceneSprocketsPBR builds PBRLight and PBREnvironment, which MetalSprocketsPBR removed

+++
status: closed
priority: medium
kind: enhancement
labels: area:renderer, lighting, subtask, effort:s
created: 2026-11-18T19:25:51Z
updated: 2026-11-18T19:37:16Z
closed: 2026-11-18T19:37:16Z
+++

MetalSprocketsPBR (unreleased, next 0.3.0) replaced PBRLight, PBRShadowUniforms and PBREnvironment with MetalSprocketsLighting's LightingLight, LightingShadowUniforms and LightingEnvironment, and PBRMaterial's initializers no longer throw. SceneSprocketsPBR (PBRSceneGraph.pbrLight(worldTransform:light:), PBRMaterialRenderer's environment, PBRShadows use) and the demos do not build against that version.

Part of #547.

---

## 552: Changes across SceneSprockets' sibling packages need a chain of releases

+++
status: closed
priority: low
kind: task
labels: proposal, effort:l
milestone: Nice-to-have
created: 2026-11-19T01:14:33Z
updated: 2026-11-20T06:33:21Z
closed: 2026-11-19T03:21:00Z
+++

SceneSprockets depends on several sibling packages that have no other users:

- MetalSprocketsLighting: used only by MetalSprocketsPBR and SceneSprockets.
- MetalSprocketsPBR: used only by MetalSprocketsGLTF, SceneSprockets and SceneSprocketsAddOns.
- MetalSprocketsGLTF: used only by SceneSprockets (and its own GLTFViewer demo).

A change that crosses them needs a release of each, in dependency order. The shared lighting work (#547) needed eight tags across four repos (Lighting 0.0.2-0.0.4, PBR 0.3.0 and 0.4.0, GLTF 0.2.0 and 0.3.0) plus ordered pushes.

MetalCompilerPlugin does not recompile a .metal file when a header from another package changes, so cross-package shader edits can pass on a stale metallib (seen with SceneSprocketsAddOns' voxel and SDF shaders during #547).

SceneSprocketsAddOns follows SceneSprockets' main branch while SceneSprockets' demo depends on SceneSprocketsAddOns. This loop causes the 'conflicting identity for scenesprockets' warning and forces a fixed push order.

## Proposed (per schwa; maybe, not decided)

- Roll MetalSprocketsLighting into SceneSprockets as its own products.
- Possibly roll in MetalSprocketsPBR and MetalSprocketsGLTF, unless they should stay standalone libraries.
- SceneSprocketsAddOns stays standalone; it would depend on tagged SceneSprockets releases instead of main.

Costs: one-time migration (history, issue trackers, manifests), shared versioning, larger download for anyone using only PBR or glTF.

---

## 553: Draco compressed meshes are not supported

+++
status: open
priority: low
kind: feature
labels: effort:l, area:extensions, deferred, gltf
milestone: Assets-and-Materials
created: 2026-11-19T02:12:55Z
updated: 2026-11-23T02:14:51Z
+++

Primitives using KHR_draco_mesh_compression cannot be decoded; GLTFViewer lists the glTF-Draco variants of about 20 sample models (none a default variant) as unsupported. Meshopt compression is supported (MetalSprocketsGLTFMeshopt).

Needs Google's Draco decoder (Apache-2.0, large C++), most likely in SwiftGLTF. Deferred: no default sample needs it.

Was MetalSprocketsGLTF#8 (moved with the package, #552).

---

## 554: AnimationPointerUVs runs at ~90 fps while animating

+++
status: closed
priority: low
kind: bug
labels: area:performance, effort:m, gltf
milestone: Performance
depends: 573
created: 2026-11-19T02:12:55Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-20T01:22:43Z
+++

In GLTFViewer (Release, 120 Hz display) AnimationPointerUVs runs at ~90 fps with its animation playing. Headless (ms-gltf-render --benchmark 60 --orbit --animation 0, Release, M5 Max): ~4.8 ms CPU, <1 ms GPU per frame. The scene has 132 primitives, 82 materials (9 transmissive, 3 blended) and animates material texture transforms through KHR_animation_pointer, so each frame also pays for the transmission pre-passes, per-batch drawing of the 3 blended primitives, and per-frame material uniform arrays for the merged sets. Not yet profiled.

State: the benchmark measures 4.4 ms CPU per frame (Release, M5 Max), within 120 Hz. Re-measure in the app before working on it. Related: material pointer strings parsed on every pose (was MetalSprocketsGLTF#167).

Was MetalSprocketsGLTF#75 (moved with the package, #552).

- `2026-11-19T03:58:37Z`: #545 has merged vs per-batch numbers for this scene (2.93 vs 19.27 ms CPU); #571 is a related slowdown in NodePerformanceTest.
- `2026-11-20T01:22:43Z`: Re-measured (MetalSprockets 0.3.8, DrawList rendering #582, Release, M5 Max). Headless, the issue's command (render --benchmark 60 --orbit --animation 0): frame 3.06 ms, CPU 2.73 ms, GPU 0.31 ms (was ~4.8 ms CPU). GLTFViewer with the animation playing: steady 60 FPS, frame 16.7 ms, GPU ~2.5 ms on the built-in display; the machine is in Low Power Mode (pmset powermode 1), which caps the display at 60 Hz, so 120 Hz was not checked in the app. The CPU frame cost is well within the 8.3 ms 120 Hz budget.

---

## 555: CarConcept runs at ~110 fps

+++
status: open
priority: low
kind: bug
labels: area:performance, effort:s, deferred, gltf
milestone: Big-World
created: 2026-11-19T02:12:55Z
updated: 2026-11-23T02:14:51Z
+++

In GLTFViewer (Release, 120 Hz display) CarConcept runs at ~110 fps. Headless (ms-gltf-render --benchmark 60 --orbit, Release, M5 Max): ~3.8 ms CPU, <1 ms GPU per frame. 109 primitives, of which one has a transmissive material; that single material turns on the transmission pre-passes (opaque scene, back faces, mipmaps) for the whole scene. Likely the fixed cost of those passes; not yet profiled. The benchmark now measures 3.4 ms CPU per frame, within 120 Hz; re-measure in the app before working on it. Related: #583.

Was MetalSprocketsGLTF#76 (moved with the package, #552).

---

## 556: KHR_gaussian_splatting is not supported

+++
status: open
priority: low
kind: feature
labels: area:extensions, effort:l, deferred, gltf
milestone: Assets-and-Materials
created: 2026-11-19T02:12:55Z
updated: 2026-11-23T02:14:51Z
+++

Primitives using KHR_gaussian_splatting (point primitives with Gaussian splat attributes) are not drawn as splats. Supporting it means a separate splat renderer (sorting, splat rasterisation), not a material change.

Suggested: decode the splat attributes into MetalSprocketsGaussianSplats and render with one of its renderers, rather than writing a splat renderer here.

Was MetalSprocketsGLTF#85 (moved with the package, #552).

---

## 557: EXT_lights_ies is not supported

+++
status: open
priority: low
kind: feature
labels: area:extensions, effort:m, deferred, gltf
milestone: Assets-and-Materials
created: 2026-11-19T02:12:55Z
updated: 2026-11-23T02:14:51Z
+++

Photometric lights defined by EXT_lights_ies (IES light profiles) are ignored.

Was MetalSprocketsGLTF#87 (moved with the package, #552).

---

## 558: Benchmark suite misses several draw paths

+++
status: closed
priority: low
kind: task
labels: area:performance, area:testing, effort:s, gltf
milestone: Performance-2
created: 2026-11-19T02:12:55Z
updated: 2026-11-22T17:36:55Z
closed: 2026-11-22T17:36:55Z
+++

The bench suite (ms-gltf-render bench, GLTFBenchCommand.scenes) has 11 scenes picked by hand. Paths with no scene, so their regressions go unnoticed:
- morph targets (e.g. AnimatedMorphCube, MorphStressTest, or a skinned+morphed character);
- diffuse transmission (DiffuseTransmissionPlant), sheen (SheenWoodLeatherSofa, GlamVelvetSofa), clearcoat, iridescence, anisotropy, dispersion: material lobes that add shader cost;
- KHR_materials_variants switching and node visibility;
- large texture sets / many materials (FlightHelmet, Sponza already partly);
- the environment background (--background) and the transmission pre-pass at larger sizes;
- point/line primitives (MeshPrimitiveModes);
- a scene with many lights (punctual lights loop), e.g. LightsPunctualLamp or PlaysetLightTest;
- load time, which is not measured at all (large files: Sponza, ABeautifulGame, CarConcept).
Also worth considering: a second resolution (GPU-bound at 4K) and scenes that are GPU-heavy rather than CPU-heavy. Adding scenes means re-recording each machine's baseline (just bench-record) and keeping the suite's run time reasonable (about a minute now).

Was MetalSprocketsGLTF#113 (moved with the package, #552).

- `2026-11-22T17:36:55Z`: Added bench scenes: MorphStressTest (animated morphs), ClearCoatCarPaint, SheenWoodLeatherSofa, DiffuseTransmissionPlant, IridescenceLamp, AnisotropyBarnLamp, DispersionTest (material lobes), MeshPrimitiveModes (points/lines), LightsPunctualLamp (many lights), FlightHelmet (many textures). Load time is measured per scene (fastest of the rounds), stored in the baseline as loadTimes and gated with --load-margin (25%) and --load-noise-floor (5 ms). Verified the new scenes load and render. Baselines need re-recording on each machine (just bench-gltf-record) for the new scenes and load times. Variants switching, background/transmission at size and 4K moved to #608.

---

## 559: Immersive rendering has no antialiasing

+++
status: open
priority: low
kind: enhancement
labels: effort:m, deferred, gltf, area:renderer
milestone: Rendering
created: 2026-11-19T02:12:55Z
updated: 2026-11-23T02:14:51Z
+++

In GLTFViewer's immersive space, edges show stair-stepping, more visible toward the edges of the view where foveation lowers resolution. MetalSprockets' ImmersiveLayerConfiguration does not request multisampling, and PBRImmersiveScene renders at one sample. Wanted: MSAA (or another antialiasing) in the immersive path, checking that CompositorServices layered targets and foveation (rasterization rate maps) support it, and the GPU cost on Vision Pro.

State: MetalSprockets' immersive runtime has no multisample support, so this needs a MetalSprockets change first, and its GPU cost can only be measured on a Vision Pro.

Was MetalSprocketsGLTF#146 (moved with the package, #552).

---

## 560: Verify on device that immersive no longer aborts on line and point primitives

+++
status: open
priority: medium
kind: task
labels: effort:xs, deferred, gltf, area:renderer
milestone: Rendering
created: 2026-11-19T02:12:56Z
updated: 2026-11-23T02:14:51Z
+++

On Vision Pro, opening the model after the Showcase in the immersive space aborted with Metal validation: 'Only triangles may be drawn when using a rasterization rate map' (drawIndexedPrimitives). Fixed in e6f4bb6d: PBRImmersiveScene sets PBRRenderer.drawsTrianglesOnly, so point and line primitives are skipped in immersive (still drawn in windows); TrianglesOnlyTests covers it on macOS. To verify on device: open that model (and a points/lines sample such as MeshPrimitiveModes) in immersive with foveation on; no abort, triangles visible, lines and points absent.

Was MetalSprocketsGLTF#152 (moved with the package, #552).

---

## 561: Malformed glTF input can crash the loader

+++
status: closed
priority: medium
kind: task
labels: effort:xl, area:testing, has-subtasks, gltf
milestone: Reliability
depends: 563, 564, 565, 566
created: 2026-11-19T02:12:56Z
updated: 2026-11-21T02:41:45Z
closed: 2026-11-21T02:41:45Z
+++

Loading or animating a malformed or hostile glTF/GLB should produce an error or a warning, never a crash (precondition, fatalError, out-of-range index, force unwrap, integer overflow, unbounded allocation).

There is no fuzz coverage of the load and pose paths today, so crashes on bad input are found only by accident (for example the Transform3D precondition described in MetalSprocketsGLTF#179).

Areas to cover: JSON structure, accessor/bufferView offsets, counts and strides, sparse accessors, node hierarchy indices, skins, animation samplers and pointers, extensions (meshopt, Basis, instancing, lights, image-based lights), and texture data.

Was MetalSprocketsGLTF#180 (moved with the package, #552).

- `2026-11-21T02:41:45Z`: All areas covered by fuzz tests (#563 structure/indices, #564 accessors/buffer views/GLB, #565 animations/posing, #566 extensions/KTX2; texture data by MalformedTextureTests). Deep SceneGraph hierarchies remain open as #603.

---

## 562: Resources.load does every loading step in one function; non-material extensions are spread across files

+++
status: closed
priority: low
kind: task
labels: effort:l, area:architecture, gltf
milestone: Physics-and-Scene
created: 2026-11-19T02:12:56Z
updated: 2026-11-22T17:43:14Z
closed: 2026-11-22T17:43:14Z
+++

GLTFAsset.Resources.load (GLTFAssetLoading.swift, about 90 lines) does all of these in one function:
- checks required extensions
- loads textures and materials
- builds geometry
- builds skins and animations
- filters out channels that animate matrix nodes
- reads EXT_mesh_gpu_instancing matrices
- decodes EXT_lights_image_based lights
- parses material animation properties

Material extensions have one feature table (GLTFMaterialFeature.all). Non-material extensions (instancing, image-based lights, node visibility, variants) do not. Their code is split between Resources.load, GLTFSceneContents, and the hand-written GLTFAsset.builtInExtensions list in GLTFLoadOptions.swift.

Warnings are plain [String], so DisabledExtensionsTests, InstancingTests, ImageBasedLightTests and AssetLoadingTests check them by matching substrings. No loading step can be tested on its own.

State: partly done; Resources.load is now about 60 lines. Decided: add a feature table for non-material extensions (instancing, image-based lights, node visibility, variants), like GLTFMaterialFeature.all, and make GLTFAsset.warnings typed instead of [String].

Was MetalSprocketsGLTF#188 (moved with the package, #552).

- `2026-11-22T17:43:14Z`: GLTFAsset.warnings is now [GLTFWarning] (kind + description). Added GLTFExtensionFeature.all, which drives builtInExtensions and runs the instancing and image-based-light load steps. Resources.load is split into checkRequiredExtensions/loadMaterials/loadGeometry/loadSkins plus the feature steps. Tests check kinds, and new LoadingStepTests cover the steps alone. Node visibility and variants stay in GLTFSceneContents (scene flattening); the table only names them.

---

## 563: Malformed JSON structure and indices can crash the loader

+++
status: closed
priority: medium
kind: task
labels: effort:m, area:testing, subtask, gltf
milestone: Reliability
created: 2026-11-19T02:12:56Z
updated: 2026-11-21T02:22:02Z
closed: 2026-11-21T02:22:02Z
+++

Part of #561. Loading or posing malformed input in this area must produce an error or warning, never a crash (precondition, fatalError, out-of-range index, force unwrap, integer overflow, unbounded allocation). Acceptance: a fuzz or malformed-input test covers the area and finds no crash. Area: JSON structure, node hierarchy indices, skins and other cross-object indices.

Was MetalSprocketsGLTF#191 (moved with the package, #552).

- `2026-11-21T02:22:02Z`: Fuzz test MalformedDocumentTests.structureAndIndices covers structure and cross-object indices; crashes it found are fixed.

---

## 564: Malformed accessors and buffer views can crash the loader

+++
status: closed
priority: medium
kind: task
labels: effort:m, area:testing, subtask, gltf
milestone: Reliability
created: 2026-11-19T02:12:56Z
updated: 2026-11-21T02:28:31Z
closed: 2026-11-21T02:28:31Z
+++

Part of #561. Loading or posing malformed input in this area must produce an error or warning, never a crash (precondition, fatalError, out-of-range index, force unwrap, integer overflow, unbounded allocation). Acceptance: a fuzz or malformed-input test covers the area and finds no crash. Area: accessor and bufferView offsets, counts, strides, sparse accessors.

Was MetalSprocketsGLTF#192 (moved with the package, #552).

- `2026-11-21T02:28:31Z`: MalformedDocumentTests.accessorsAndBufferViews and glbContainer cover accessors, buffer views, sparse data and GLB framing; the loader now checks them before SwiftGLTF reads.

---

## 565: Malformed animations can crash loading or posing

+++
status: closed
priority: medium
kind: task
labels: effort:m, area:testing, subtask, gltf
milestone: Reliability
created: 2026-11-19T02:12:56Z
updated: 2026-11-21T02:33:00Z
closed: 2026-11-21T02:33:00Z
+++

Part of #561. Loading or posing malformed input in this area must produce an error or warning, never a crash (precondition, fatalError, out-of-range index, force unwrap, integer overflow, unbounded allocation). Acceptance: a fuzz or malformed-input test covers the area and finds no crash. Area: animation samplers, channels and KHR_animation_pointer targets, through both loading and GLTFPoser.

Was MetalSprocketsGLTF#193 (moved with the package, #552).

- `2026-11-21T02:33:00Z`: MalformedDocumentTests.animations and samplerShapes fuzz samplers, channels and KHR_animation_pointer targets through GLTFPoser and the scene graph import; fixes landed here and in #564.

---

## 566: Malformed extension data can crash the loader

+++
status: closed
priority: medium
kind: task
labels: effort:m, area:testing, subtask, gltf
milestone: Reliability
created: 2026-11-19T02:12:56Z
updated: 2026-11-21T02:41:41Z
closed: 2026-11-21T02:41:41Z
+++

Part of #561. Loading or posing malformed input in this area must produce an error or warning, never a crash (precondition, fatalError, out-of-range index, force unwrap, integer overflow, unbounded allocation). Acceptance: a fuzz or malformed-input test covers the area and finds no crash. Area: extensions (meshopt, Basis, EXT_mesh_gpu_instancing, KHR_lights_punctual, EXT_lights_image_based).

Was MetalSprocketsGLTF#194 (moved with the package, #552).

- `2026-11-21T02:41:41Z`: MalformedDocumentTests.extensionData fuzzes meshopt, image-based lights, punctual lights, instancing and material extensions; MalformedKTX2Tests fuzzes KTX2 (Basis and ASTC) headers and bytes.

---

## 567: Explore RoboCloth cloth materials

+++
status: open
priority: low
kind: feature
labels: effort:m, deferred, pbr, area:materials
milestone: Assets-and-Materials
created: 2026-11-19T02:12:56Z
updated: 2026-11-23T02:14:51Z
+++

RoboCloth (https://github.com/theialab/robocloth, local copy in ~/Projects/Vendor) has 500 captured cloth materials. They are released as neural BRDFs (a 16-channel latent texture plus a shared MLP) and as a Disney PBR fit.

Findings:
- Checkpoints: HF `theialab/RoboCloth-assets`, `checkpoints/stage2/RoboCloth/<material>/PBR_epoch*.ckpt`.
- Licenses: code Apache-2.0; dataset and checkpoints CC BY 4.0 (attribution needed).
- PBR latent layout (`rendering/brdf_plugin/material/anisotropic_pbr.py`): [0:12] baseColor(3), ao, roughness, metallic, ior, aniso_strength, aniso_rot, specularTint, sheen, sheenTint; [12:28] neural-geometry latent; [28:34] predicted normal(3) + tangent(3). 2048² texture.

Option 1 (do first, effort:m): bake the PBR fit.
- uv script: load the checkpoint, decode the latent with the same activations/ranges as `PBRDecoder`, write base color, ORM, anisotropy, sheen and normal maps.
- Map Disney sheen/sheenTint to glTF sheen color/roughness. Check that anisotropy rotation and the tangent frame match our conventions.
- This is an approximation: the neural-geometry UV-offset MLP cannot be baked.

Option 2 (research, effort:l-xl): neural BRDF fragment shader.
- MLP weights in a buffer, latent in 4 RGBA16F textures, about 200K MACs per light sample.
- No pre-filtered IBL: needs many env samples or an analytic ambient fallback.
- A separate material type outside the glTF model.

Verify: compare against their Mitsuba renders (cloth_on_bar).

Was MetalSprocketsPBR#20 (moved with the package, #552).

---

## 568: Imported Lighting, PBR and glTF code does not follow SceneSprockets' SwiftLint rules

+++
status: closed
priority: low
kind: task
labels: effort:m
created: 2026-11-19T02:14:13Z
updated: 2026-11-19T03:11:55Z
closed: 2026-11-19T03:11:55Z
+++

The code moved in with #552 (MetalSprocketsLighting, MetalSprocketsPBR, MetalSprocketsGLTF and the GLTFViewer example) was written against looser SwiftLint rules. Under SceneSprockets' configuration it has 182 warnings, mostly conditional_returns_on_newline (55), discouraged_optional_collection (42), force_unwrapping (26) and multiline argument and chain rules (45).

Each imported folder has a .swiftlint.yml that disables those 12 rules, so the code lints clean for now. Expected: the code meets the shared rules and the nested .swiftlint.yml files are removed.

---

## 569: PBR is split across two modules, MetalSprocketsPBR and SceneSprocketsPBR

+++
status: open
priority: low
kind: task
labels: proposal, area:renderer, effort:m
milestone: Rendering
created: 2026-11-19T02:43:31Z
updated: 2026-11-20T06:32:25Z
+++

Since #552, both PBR modules live in this package:

- MetalSprocketsPBR: the renderer (PBRMaterial, PBRModel, PBRRenderer, PBRScene, shaders), with no scene graph dependency. MetalSprocketsGLTF and the GLTFViewer example use it on its own.
- SceneSprocketsPBR: the scene graph bridge (PBRSceneMaterial, PBRMaterialRenderer, glTF and Model I/O scene loaders, archive support).

Users of the scene graph have to know about and import both, and the names do not say which is the engine and which is the adapter. The split dates from when they were separate repositories.

## Proposed (per schwa; maybe, not decided)

Merge them into one module. Trade-off: using the PBR renderer without the scene graph would then pull in SceneSprockets. Blinn-Phong is split the same way (shaders in SceneSprocketsShaders, renderer in SceneSprocketsBlinnPhong).

Merging only the two modules creates a dependency cycle: MetalSprocketsGLTF depends on MetalSprocketsPBR, and SceneSprocketsPBR depends on MetalSprocketsGLTF (GLTFSceneGraph.swift, GLTFSceneGraph+Export.swift and ModelFile.swift import it). One merged PBR module would need glTF, and glTF needs it.

Ways out:
1. Merge the two, and move the glTF and Model I/O scene loaders (GLTFSceneGraph*, ModelFile, ModelIOSceneGraph) into MetalSprocketsGLTF. PBR then has no glTF dependency. Smallest change that yields one PBR module.
2. Merge MetalSprocketsPBR, MetalSprocketsGLTF and SceneSprocketsPBR into one module.

Either way the merged PBR module depends on the scene graph, so GLTFViewer and ms-gltf-render would pull in SceneSprockets. Left for now (per schwa).

---

## 570: MetalSprocketsLighting, MetalSprocketsPBR and MetalSprocketsGLTF repositories are still live after the move

+++
status: closed
priority: low
kind: task
labels: effort:s
depends: 552
created: 2026-11-19T02:45:09Z
updated: 2026-11-19T03:23:53Z
closed: 2026-11-19T03:23:53Z
+++

#552 copies MetalSprocketsLighting, MetalSprocketsPBR and MetalSprocketsGLTF into this package. Their separate repositories still look active: their READMEs give their own install instructions, MetalSprocketsGLTF and MetalSprocketsPBR still list open issues (now re-filed here as #553-#567, and #545 for MetalSprocketsPBR#37), and nothing marks them as moved.

SceneSprocketsAddOns still depends on the MetalSprocketsPBR repository; it has to use SceneSprockets' MetalSprocketsPBR product first.

Expected, once #552 lands:
- Each repository's README says it moved into SceneSprockets and shows the new product line.
- Their open issues are closed with pointers to the re-filed issues here.
- The repositories are archived on GitHub (read-only; existing tags such as PBR 0.4.0 and glTF 0.3.0 keep resolving).

- `2026-11-19T03:23:53Z`: Done: MetalSprocketsPBR and MetalSprocketsGLTF are archived on GitHub with no open issues. MetalSprocketsLighting never had a GitHub repo. README 'moved' notes were skipped (repos archived first).

---

## 571: NodePerformanceTest is 8x slower than its benchmark baseline

+++
status: closed
priority: high
kind: bug
labels: area:performance, effort:m, gltf
milestone: PBR-Merged-Geometry
created: 2026-11-19T03:53:06Z
updated: 2026-11-20T06:32:53Z
closed: 2026-11-19T05:54:20Z
+++

ms-gltf-render bench (Release, M5 Max, Mac17,6, merging on) reports NodePerformanceTest at ~54.3 ms CPU / ~4.0 ms GPU per frame. The baseline in Benchmarks/glTF/Mac17,6.json (recorded 2026-10-06) is 6.7 ms CPU / 1.15 ms GPU. Reproduced on two runs. Other scenes are within or below their baselines (Sponza is noisy, +18% to +49%).

The slowdown happened between the baseline recording and #552; that history is in the archived MetalSprocketsPBR/MetalSprocketsGLTF repos.

Repro: just bench-gltf NodePerformanceTest

\- `2026-11-19T03:58:37Z`: Found while benchmarking #545 with the tool from #572. Also see #554 (AnimationPointerUVs frame time).
\- `2026-11-19T05:04:49Z`: Cause: MetalSprockets#581. RecordingScope cast every retained allocation to MTLResource (slow Objective-C conformance check), and argument buffers (#579) pass shared textures many times per submission. ~61% of samples were in that cast.

Fix (MetalSprockets 1fc95602, local; not released): retain each allocation once per submission. With it (local path build, Release, M5 Max), bench CPU / GPU ms:
NodePerformanceTest 54.3/4.0 -> 10.4/1.6; CarConcept 2.42 -> 1.54; Sponza 1.34 -> 0.65; AnimationPointerUVs 2.93 -> 2.34; every scene faster.

NodePerformanceTest is still +56% CPU over the Oct 6 baseline (6.7 ms). The rest of the profile is MetalSprockets per-element work (reconcile, draw binding); no single hot spot. Not closing until a MetalSprockets release with the fix is used here.

- `2026-11-19T05:54:20Z`: Fixed by MetalSprockets 0.3.6 (#581), required since 7a1dc9ad: 54.3 -> 10.3 ms CPU. The remaining gap to the Oct 6 baseline (+55%) is tracked in #574.

---

## 572: Benchmark cannot compare merged and per-batch PBR drawing

+++
status: closed
priority: medium
kind: task
labels: area:performance, effort:s, gltf
milestone: PBR-Merged-Geometry
created: 2026-11-19T03:58:37Z
updated: 2026-11-20T06:32:53Z
closed: 2026-11-19T03:58:37Z
+++

ms-gltf-render bench always drew with merged geometry: PBRRenderer.usesMergedGeometry was internal and PBRScene built its renderers with the default, so #545 had no way to measure per-batch drawing on real scenes.

Fixed in 4be90eac: PBRScene.usesMergedGeometry (package) passes the setting to its renderers, and bench --no-merging uses it (never compares or records a baseline). Results are on #545.

---

## 573: PBR material data is copied per merged set and rebuilt whole when one material changes

+++
status: closed
priority: medium
kind: enhancement
labels: area:renderer, area:performance, effort:l
milestone: PBR-Merged-Geometry
created: 2026-11-19T04:09:28Z
updated: 2026-11-20T06:32:53Z
closed: 2026-11-19T06:31:29Z
+++

Material uniforms and textures live in several places: each merged set copies its batches' uniforms into a material buffer and its textures into an ArgumentBuffer at build time (PBRMergedGeometry), and the per-batch path binds each batch's uniforms by value plus the material's own ArgumentBuffer.

Effects:
- A material changed after the model is built is not seen on the merged path unless an override or animation applies (#479).
- One animated material rebuilds the uniform array of its whole merged set every frame (#554).
- A texture override builds a new ArgumentBuffer for its whole merged set every frame.

Expected: one material table per model, shared by both paths and referenced by index, where a change costs work in proportion to what changed, without racing frames the GPU is still reading.

MetalSprockets' ArgumentBuffer (checked 0.3.4) is copy-on-write: any set() drops the built version, and the next bind allocates a new MTLBuffer and rewrites every element. Draws in flight keep their version, so it is race-free, but one changed field in a model-wide table still costs a full rebuild and an allocation each frame. Field-granular updates need a MetalSprockets change.

RFC: RFCs/0001-pbr-performance.md option 1.

- `2026-11-19T04:15:24Z`: Needs MetalSprockets#580 (field-level ArgumentBuffer updates).
- `2026-11-19T05:41:45Z`: Implemented in cb29f2e8 (per-renderer PBRMaterialTable, both paths). Paused: AnimationPointerUVs merged is 2.34 -> 2.76 ms CPU from ArgumentBuffer's per-version cost; needs MetalSprockets#582. Static scenes unchanged. Measured with the local MetalSprockets (includes #581, unreleased).
- `2026-11-19T06:06:31Z`: MetalSprockets#582 fixed locally (unreleased): AnimationPointerUVs merged 2.76 -> 2.47 ms CPU (2.34 before the table). Static scenes unchanged.
- `2026-11-19T06:31:29Z`: Done with MetalSprockets 0.3.7 (#582): AnimationPointerUVs merged ~2.5 ms CPU (2.34 before the table, 2.76 with the table on 0.3.6). Static scenes unchanged.

---

## 574: glTF benchmark baseline predates current MetalSprockets

+++
status: closed
priority: medium
kind: task
labels: area:performance, effort:s, gltf
milestone: PBR-Merged-Geometry
created: 2026-11-19T05:54:15Z
updated: 2026-11-20T06:32:53Z
closed: 2026-11-19T14:39:14Z
+++

Benchmarks/glTF/Mac17,6.json was recorded 2026-10-06. With MetalSprockets 0.3.6, bench still flags NodePerformanceTest as a regression (10.3 ms CPU vs 6.7 ms baseline, +55%) and most other scenes run 20-55% under their baselines, so the comparison no longer shows real changes.

The remaining NodePerformanceTest gap has no single hot spot in a Time Profiler run (#571); it is spread over MetalSprockets reconciliation and draw binding.

- `2026-11-19T14:39:14Z`: Re-recorded with MetalSprockets 0.3.7 and the material table (just bench-gltf-record). NodePerformanceTest's +56% over the Oct 6 baseline is kept as the new normal; it is per-element MetalSprockets cost (MetalSprockets#583), with no single hot spot.

---

## 575: PBRMaterial builds an argument buffer that no draw uses

+++
status: closed
priority: low
kind: task
labels: area:renderer, effort:xs
milestone: PBR-Merged-Geometry
created: 2026-11-19T05:54:15Z
updated: 2026-11-20T06:32:53Z
closed: 2026-11-19T06:01:40Z
+++

Since the material table (#573), draws read material textures from PBRMaterialTable. Each PBRMaterial still built its own PBRMaterialResources ArgumentBuffer (PBRMaterial.resources) holding its texture and sampler values. Nothing bound it, so it never allocated a GPU buffer, but every material kept the object.

---

## 576: Per-batch PBR draws bind every buffer per batch

+++
status: closed
priority: high
kind: enhancement
labels: area:renderer, area:performance, effort:m
milestone: PBR-Merged-Geometry
created: 2026-11-19T05:54:15Z
updated: 2026-11-20T06:32:53Z
closed: 2026-11-19T14:35:48Z
+++

PBRRenderer.draw(_:materials:) binds, for every batch: the asset's vertex buffer at the primitive's first vertex, the batch's instances, the material table and the material index. The vertex and index buffers are shared by every primitive of the asset, so most of these binds repeat. Morphed primitives need vertex IDs local to the primitive.

RFC 0001 option 3.

- `2026-11-19T14:35:48Z`: Tried: bind the material table once per pipeline, and when a pipeline's draws share geometry, bind the vertex and skin buffers once and pass baseVertex per draw (morphed draws unchanged). Tests passed. bench --no-merging, Release, M5 Max, CPU ms: NodePerformanceTest 362 -> 341, CarConcept 9.50 -> 9.36, AnimationPointerUVs 19.3 -> 19.0, BrainStem 4.89 -> 4.73; small scenes worse by 0.1-0.4 ms (ABeautifulGame 2.32 -> 2.72, SimpleInstancing 0.60 -> 0.71). Not kept: per-batch time is dominated by per-element cost (MetalSprockets#583), not binds.

---

## 577: Per-batch PBR draws are not grouped by material

+++
status: closed
priority: high
kind: enhancement
labels: area:renderer, area:performance, effort:s
milestone: PBR-Merged-Geometry
created: 2026-11-19T05:54:15Z
updated: 2026-11-20T06:32:53Z
closed: 2026-11-20T00:29:59Z
+++

Opaque per-batch draws are grouped by vertex variant and pipeline state (PBRDrawPlan.OpaqueGroup), but not ordered by material within a group, so state and bindings change between neighbouring draws more than needed.

RFC 0001 option 4.

- `2026-11-19T14:35:48Z`: Not tried. #576 showed binds are a small part of per-batch time (2-6% on large scenes); ordering draws by material saves only binds and state changes, so it is not expected to help until per-element cost drops (MetalSprockets#583).
- `2026-11-19T14:51:01Z`: Could be solved generally by MetalSprockets#585 (a List-like container for many similar draws that owns ordering by state).
- `2026-11-20T00:24:09Z`: With DrawList (#582) a group's batches are one element; ordering rows by material would only save binds the GPU does per draw, which are now per row, not per element.
- `2026-11-20T00:29:59Z`: Closing: obsolete. A pipeline group's batches are now one DrawList element (#582); there are no per-batch binds left to save by ordering.

---

## 578: Per-batch PBR drawing uses more GPU time than merged drawing

+++
status: closed
priority: low
kind: task
labels: area:performance, effort:m, investigate
milestone: PBR-Merged-Geometry
created: 2026-11-19T05:54:15Z
updated: 2026-11-20T06:32:53Z
closed: 2026-11-20T00:29:59Z
+++

bench --no-merging uses more GPU time than bench on several scenes with about the same number of Metal draws (Release, M5 Max, MetalSprockets 0.3.6 with the material table): NodePerformanceTest 6.0 vs 1.5 ms, AnimationPointerUVs 1.2 vs 0.3 ms, CarConcept 1.35 vs 0.57 ms, BrainStem 0.31 vs 0.12 ms. Cause not known; not profiled on the GPU.

- `2026-11-20T00:29:59Z`: Closing: obsolete. There is no separate per-batch path any more (#582).

---

## 579: PBRMaterial initializers take a device they do not use

+++
status: closed
priority: high
kind: task
labels: area:renderer, effort:s
milestone: PBR-Merged-Geometry
created: 2026-11-19T06:10:23Z
updated: 2026-11-20T06:32:53Z
closed: 2026-11-19T14:08:44Z
+++

Since #575 removed the per-material argument buffer, PBRMaterial.init(name:uniforms:doubleSided:renderState:textureTransforms:textureBindings:device:) ignores its device argument (declared 'device _:'). The convenience init with placeholder: forwards it. About 25 callers in SceneSprockets (sources, tests, GLTFViewer, SceneSprocketsDemo, Composer) still pass a device.

---

## 580: READMEs give xcb commands

+++
status: closed
priority: low
kind: documentation
labels: effort:xs
created: 2026-11-19T06:16:12Z
updated: 2026-11-19T14:08:44Z
closed: 2026-11-19T14:08:44Z
+++

xcb is not a standard tool, so readers cannot run these commands as written:
- README.md:84: `xcb run scenesprockets-demos`
- Examples/SceneSprocketsDemo/Packages/SceneSprocketsDemoSupport/README.md:6: `xcb run scenesprockets-demos`

MetalSprockets/README.md:205 has the same problem (`xcb test`, `xcb test -e MTL_DEBUG_LAYER=1`).

---

## 581: RFC 0001: PBR performance without forced merging

+++
status: closed
priority: medium
kind: task
labels: area:renderer, area:performance, tracking
milestone: PBR-Merged-Geometry
depends: 545, 574, 576, 577, 578, 571, 572, 573, 575, 579, 582, 582, 583
created: 2026-11-19T14:17:08Z
updated: 2026-11-20T06:32:53Z
closed: 2026-11-20T00:30:12Z
+++

Umbrella for RFCs/0001-pbr-performance.md: per-batch PBR drawing is too slow for merged sets to be optional. The work is in its dependencies.

- `2026-11-19T14:20:17Z`: MetalSprockets side: MetalSprockets#583.
- `2026-11-19T14:51:02Z`: MetalSprockets#585 proposes a general container for many similar draws, which would replace the merged path's hand-rolled batching.
- `2026-11-20T00:30:12Z`: Done: RFC 0001 is implemented (#582). Remaining follow-up: #583.

---

## 582: PBR batches draws by hand instead of with a MetalSprockets draw container

+++
status: closed
priority: low
kind: task
labels: area:renderer, area:performance, effort:l
milestone: PBR-Merged-Geometry
created: 2026-11-19T14:51:02Z
updated: 2026-11-20T06:32:53Z
closed: 2026-11-20T00:24:09Z
+++

PBRRenderer issues the draws of merged sets from one Draw closure over shared buffers (PBRMergedGeometry, mergedDrawCalls), with its own per-record tables (instances, material indices, cull mode, winding) and eligibility rules, and draws everything else one element per batch. This is a second draw path that exists only to work around MetalSprockets' per-element cost.

MetalSprockets#585 proposes a container for many similar draws. If it is implemented, PBR could draw opaque and blended batches through it and drop the hand-rolled merged path.

- `2026-11-20T00:24:09Z`: Done in the commit above: PBRMergedGeometry and PBRDrawPlan are gone; every batch draws through DrawList except morphed batches and lines fill mode (own elements; DrawList has no per-row fill mode and morphs need per-draw inputs). Merged vs list CPU ms on MetalSprockets main: NodePerformanceTest 10.1 -> 10.7, CarConcept 1.67 -> 2.4, Sponza 0.69 -> 0.83. Profiles show about equal CPU work for CarConcept; the gap is wall time (waiting), not investigated. Still pinned to MetalSprockets main until DrawList is released.

---

## 583: CarConcept frame time is 0.7 ms longer with DrawList than with merged sets

+++
status: closed
priority: low
kind: bug
labels: area:performance, effort:m, investigate, gltf
milestone: Rendering
created: 2026-11-20T00:29:59Z
updated: 2026-11-23T02:54:59Z
closed: 2026-11-23T02:54:59Z
+++

After #582 (every batch through DrawList), ms-gltf-render bench CarConcept reports ~2.4 ms CPU per frame against ~1.67 ms for the merged path (56c82e9b), both on MetalSprockets main, Release, M5 Max. Sponza: 0.83 vs 0.69 ms. Reproduced over several runs.

The bench's CPU figure is frame wall time minus GPU time. Time Profiler runs of 3000 frames of each show about the same CPU samples in measureFrames (4839 vs 4936), so the extra time is not CPU work; it is waiting somewhere in submission or completion. Cause not known. Related: #555.

- `2026-11-23T02:54:59Z`: No longer reproduces (2026-11-23, Release, M5 Max, bench --repeats 3): CarConcept 1.33 ms CPU (was 2.4; merged path was 1.67), Sponza 0.72 ms (merged 0.69). No code change; perf-only, so no unit test.

---

## 584: Renderer frustum culling tests every mesh entry

+++
status: closed
priority: low
kind: enhancement
labels: area:renderer, area:performance, effort:m, bounds
milestone: Performance
depends: 337
created: 2026-11-20T02:15:41Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-20T02:26:22Z
+++

meshEntriesInFrustum and culledMeshEntries (Renderer/Culling.swift) test every entry's world bounds each frame. SceneGraph's mesh entry index (#337) has a BVH over the same bounds, but it is rebuilt whenever the graph's revision changes, which is every frame in an animated scene, so the renderer does not use it. Cost of culling on large scenes is not measured.

- `2026-11-20T02:26:22Z`: Measured with Tests/SceneSprocketsTests/CullingBenchmark.swift (Release, M5 Max, 10,000 boxes): linear meshEntriesInFrustum 62 us; index query 5 us; index build 1,713 us; both find the same 144 entries. Linear culling is under 1% of a 120 Hz frame, and moving renderers to the index would lose the camera-relative precision (#257). Not worth doing; the index build cost is filed separately.

---

## 585: Skinned and morphed mesh entries are never culled by the mesh entry index

+++
status: closed
priority: low
kind: enhancement
labels: area:scenegraph, area:performance, effort:m, bounds
milestone: Performance
depends: 337
created: 2026-11-20T02:15:41Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-20T02:23:49Z
+++

SceneGraph's mesh entry index (#337) always returns skinned and morphed entries, because they move outside their rest bounds and the index has no posed bounds for them. Box, frustum and ray queries therefore include every skinned and morphed entry.

---

## 586: No scene query for the mesh nearest to a point

+++
status: closed
priority: low
kind: feature
labels: area:scenegraph, effort:s, bounds
milestone: Performance
depends: 337
created: 2026-11-20T02:15:41Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-20T02:20:28Z
+++

SceneGraph has box, frustum and ray queries over mesh entries (#337), but no query for the entry or surface point nearest to a world point, as SwiftMesh's TriangleBVH.closestPoint offers for one mesh.

---

## 587: Mesh entry index is rebuilt from scratch whenever the graph changes

+++
status: closed
priority: medium
kind: bug
labels: area:scenegraph, area:performance, effort:m, bounds
milestone: Performance
created: 2026-11-20T02:26:22Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-20T02:35:10Z
+++

SceneGraph's mesh entry index (MeshEntryIndex, #337) is rebuilt whenever the graph's revision changes, including transform-only changes. In an animated scene that is every frame, so the first hitTest, nearestPoint or box/frustum query of each frame pays the full build.

Measured (Tests/SceneSprocketsTests/CullingBenchmark.swift, Release, M5 Max): building the index for 10,000 boxes takes ~1.7 ms; a query takes ~5 us. Before #337, hitTest tested each entry's bounds linearly instead (not measured; a linear frustum test of the same entries takes 62 us).

So hover picking in a large animated scene is likely slower than before #337.

- `2026-11-20T02:35:10Z`: Fixed: BVH.refit updates boxes in place, keeping the tree, and the mesh entry index refits when the entries are the same submeshes in the same order (transforms or poses changed), rebuilding only when the structure changed. CullingBenchmark, 10,000 entries, Release, M5 Max: refit 120 us vs build ~1,700 us; a linear pass over entry boxes is ~60 us. Flattening the entries after a change (~2.6 ms) dominates either way and is not new.

---

## 588: Re-flattening mesh entries after a change takes ~2.6 ms for 10,000 entries

+++
status: closed
priority: medium
kind: bug
labels: area:scenegraph, area:performance, effort:m
milestone: Performance
created: 2026-11-20T02:46:36Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-20T02:57:45Z
+++

SceneGraph.meshEntries() (flattened(worldTransform:)) is cached by revision, so any change, including a transform-only change, re-walks the graph and rebuilds every entry. Renderers ask for the entries every frame, so an animated scene pays this every frame.

Measured with Tests/SceneSprocketsTests/CullingBenchmark.swift (Release, M5 Max): moving one node of a 10,000-box scene and asking for the entries again takes ~2.6 ms (animated_linear_us minus the ~60 us culling pass). At 120 Hz (8.3 ms per frame) that is about a third of the frame before any drawing.

Possibly related to node access cost (#270): flattening reads several fields of every node.

- `2026-11-20T02:57:45Z`: Fixed: MeshEntry storage splits structural fields (shared) from per-frame ones (world transform, opacity, morph weights, skin pose). After a transform-only change, flattened() re-walks the graph for world transforms and reuses each entry's structural fields instead of re-reading nodes and copying meshes, materials and arrays. CullingBenchmark, 10,000 entries, Release, M5 Max: move one node + get entries + linear cull ~3.1 ms -> ~1.44 ms. Most of what remains is the traversal itself (~140 ns per node, #270).

---

## 589: Animation blending, controller and state machine are implemented twice (glTF and scene graph)

+++
status: closed
priority: medium
kind: task
labels: area:architecture, effort:l, subtask
milestone: Performance
created: 2026-11-20T02:56:32Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-20T05:34:31Z
+++

MetalSprocketsGLTF (GLTFAnimationController, the blending in GLTFPoser, GLTFAnimationStateMachine) and SceneSprockets/AnimationBlending.swift (AnimationController, AnimationMixer, AnimationStateMachine) hold near line-for-line copies of the same logic. A diff of `advance` and of `blendedValues`/`addDeltas` shows only renames (`animation` → `clip`, `Target` → `Key`).

The rest-pose fill for partial weights, additive deltas, weight normalization, looping and phase sync must behave the same in both, but nothing enforces it: a fix in one copy does not reach the other. Neither target depends on the other, so there is no shared place for the logic today.

AnimationControllerTests and AnimationBlendingTests test the same behaviour twice.

Found in the architecture review (#477).

---

## 590: Skinned and morphed geometry for a frame is resolved in four places and passed through a per-node cache

+++
status: closed
priority: medium
kind: task
labels: area:architecture, effort:l, subtask
milestone: Performance
created: 2026-11-20T02:56:48Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-20T05:52:31Z
+++

The mesh and model matrix that a skinned or morphed entry draws with are worked out separately in:

- Deformation.swift (CPU deformation, `MeshEntry.deformed(revision:)`)
- GPUDeformation.swift (compute pre-pass, for `DrawsDeformedVertices` materials)
- Shadows.prepare (its own GPU skinning, position and influence buffers)
- each of the Blinn-Phong, ShaderMaterial and debug renderers, through `renderDeformed(revision:)`

`GPUDeformation.prepare` writes its result onto `NodeRenderCache`, and the renderers read it back later by revision. A renderer is only correct when SceneGraphElement ran the pre-pass first, and each renderer must remember to call `renderDeformed` and to skip culling for deformed entries. A custom element built on the public `renderBatches` gets none of this.

The rules for which morph targets and weights are valid are repeated in the CPU path, the GPU path and the PBR primitive input.

Found in the architecture review (#477).

---

## 591: SceneGraphElement.body decides the frame's passes and builds their elements in one 250-line function

+++
status: closed
priority: medium
kind: task
labels: area:architecture, effort:l, subtask
milestone: Performance
created: 2026-11-20T02:56:48Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-20T05:46:46Z
+++

`SceneGraphElement.body` (SceneGraphRenderer.swift) decides what a frame contains and builds the elements at the same time: post targets, shadow preparation, the deformation pre-pass, the ambient occlusion depth passes and their in-shader split, renderer pre-passes, background, batches, text, particles and soft-particle depth copy, `storesDepth`, and the order of the post passes.

It finds renderer and material abilities by downcasting to six separate protocols: PrePassRenderer, BackgroundRenderer, ShadowCasterRenderer, SamplesShadowsInShader, AppliesAmbientOcclusionInShader and DrawsDeformedVertices.

The pass decisions can only be observed by rendering, so they are covered by golden-image and pixel tests (ShadowTests, FogTests, PostProcessingTests, TransmissionTests) and not by fast tests. MetalSprocketsPBR has a tested draw plan (DrawPlanTests); the scene level has no equivalent.

Related: #512, #409.

Found in the architecture review (#477).

---

## 592: Scene lights are converted to LightingLight in three places, and the copies disagree on range

+++
status: closed
priority: low
kind: task
labels: area:architecture, effort:s, subtask
milestone: Performance
created: 2026-11-20T02:56:49Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-20T03:07:15Z
+++

`blinnPhongLights` (SceneSprocketsBlinnPhong), `shaderMaterialLights` (SceneSprocketsShaderMaterial) and `pbrLight` with `PBRMaterialRenderer.lighting` (SceneSprocketsPBR) each convert a scene light and its world transform to a `LightingLight`: forward is the node's -Z axis, cone angles become cosines, shadow slices are attached, positions are shifted to camera-relative space.

The copies have drifted:

- Range: Blinn-Phong and ShaderMaterial send 0 for an infinite range; PBR sends `light.range` unchanged.
- Cone cosines: PBR sets them only for spot lights; the other two set them for every light.
- Camera-relative shift: done inside the function for ShaderMaterial, by the caller for PBR, and elsewhere for Blinn-Phong.

Expected: one light gives the same LightingLight in every renderer.

Found in the architecture review (#477).

- `2026-11-20T02:58:33Z`: Sounds like we didn't properly unify lighting?

---

## 593: A node field is declared by hand in about seven places

+++
status: closed
priority: low
kind: task
labels: area:architecture, effort:m, subtask
milestone: Performance
created: 2026-11-20T02:56:49Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-20T03:23:37Z
+++

Each of the 25 node fields (transform, content, opacity, skin, ...) is listed separately in:

- Node.swift: a `NodeFieldStorage` variable
- Node+Fields.swift: a `FieldKeyPaths` entry, a `worldFields` slot and the computed property
- NodeComponents.swift: the component type
- `Node.clone()`
- the archive encode and decode (SceneGraph+Archive.swift)
- for render fields, the copies in `MeshEntry`

Nothing checks that the lists agree. A field missing from `clone()` or the archive fails silently: the value is dropped.

Note: field access is performance-tuned (#283, #270), and the lists are next to the flattening code of #588.

Found in the architecture review (#477).

---

## 594: MeshEntry's copies of node render fields and the archive encode/decode are not checked against the node field list

+++
status: closed
priority: low
kind: task
labels: effort:s, area:scenegraph, area:architecture
milestone: Physics-and-Scene
created: 2026-11-20T03:23:37Z
updated: 2026-11-22T17:10:53Z
closed: 2026-11-22T17:10:53Z
+++

After #593, NodeFieldSlot records each field's archive keys and clone() copies fields from worldFields, and NodeFieldListTests checks the lists agree. Two lists remain unchecked:

- MeshEntry copies render fields (opacity, categoryBitMask, renderingOrder, ...) by hand. A new render field missing there is silently not drawn with.
- The test only checks that every ArchiveKeys case belongs to a field. It does not check that encode(to:) and decodeArchive(from:) actually write and read each field, so a field can still be dropped from an archive.

- `2026-11-22T17:10:53Z`: NodeFieldSlot.name (from the key path). everyWorldFieldIsPlacedForDrawing maps every world field to the MeshEntry property it is drawn from (checked by Mirror) or to an explicit not-in-MeshEntry reason; everyArchivedFieldRoundTrips gives each archived field a sample (or names the round-trip test that covers it) and checks it is written and read back unchanged. Both fail for a new field until it is placed. Verified: dropping renderingOrder's decode makes the archive test fail.

---

## 595: Shadow casters and PBR primitives still resolve skinned and morphed geometry on their own

+++
status: closed
priority: low
kind: task
labels: effort:m, area:renderer, area:architecture
milestone: Rendering
created: 2026-11-20T05:52:31Z
updated: 2026-11-23T04:43:41Z
closed: 2026-11-23T04:43:41Z
+++

After #590, SceneGraphElement resolves deformation once for renderers that draw plain vertex buffers (MeshEntry.resolvingDeformation), and MeshEntry.validMorphs is the rule for valid morph targets and weights on the CPU and GPU paths. Two places still decide this on their own:

- Shadows.prepare skins casters on the GPU with its own position and influence buffers, and uses CPU deformation for morphed casters.
- The PBR primitive input (PBRSceneGraph.swift) keeps morph targets only when every target is valid, which differs from validMorphs.

Found while working on #590. The PBR part is done (PBR now uses validMorphs); the shadow casters remain.

Sharing GPUDeformation for casters means: run the deformation pass for every skinned or morphed caster, before the shadow pass (today it runs after); casters draw the deformed vertex buffers with the mesh's layout instead of CPU-built position buffers; the receiver mask and see-through (#541) caster pipelines change the same way. PBR skinned meshes would be deformed in compute for shadows and again in the PBR shader: more memory, but cheaper than skinning per point-light view, and no CPU morphing.

Decided (2026-11-23): route shadow casters through the shared GPUDeformation pass? Decision: yes; remove the shadow-specific skinning shaders and CPU morphing.

---

## 596: No simple way to create billboards with alignment options

+++
status: open
priority: low
kind: enhancement
labels: effort:s, area:scenegraph
milestone: Physics-and-Scene
created: 2026-11-20T05:56:30Z
updated: 2026-11-23T12:30:08Z
+++

There is no easy way to make a billboard with alignment options (facing the camera, "tree style" upright, and so on). Constraint.billboard(freeAxes:) exists (freeAxes: .y is tree-style), but a billboard still takes a quad, a material and a constraint set up by hand. Related: #400.

Decided (2026-11-23): is the gap a one-call billboard node plus more alignment modes? Decision: yes: a convenience billboard node with screen-aligned, camera-facing and axis-locked modes.

---

## 597: No way to pre-warm a scene before its first frame (pipelines, models, shaders, caches)

+++
status: open
priority: low
kind: enhancement
labels: area:renderer, effort:l
milestone: Rendering
created: 2026-11-20T06:03:21Z
updated: 2026-11-20T06:32:25Z
+++

Split out of #95.

SceneView and SceneGraphElement cannot do their setup before content is first drawn, the way SCNSceneRenderer.prepare(_:shouldAbortBlock:) and prepare(_:completionHandler:) do in SceneKit. The first frame that shows new content or a new material pays for all of it, which can cause a hitch. See docs/SceneKitComparison.md.

Work that happens lazily on first use today:

- Render and compute pipelines, compiled by MetalSprockets' per-view PipelineCache. Only MetalSprockets can fill that cache: MetalSprockets#596.
- Shader libraries and kernels loaded once into static caches (Blinn-Phong, ShaderMaterial, fog, shadow mask, GPU deformation, post-processing).
- PBR models built from the scene graph.
- CPU-readable mesh copies, shape meshes and text meshes.
- GPU deformation state, shadow maps, ambient occlusion targets, and the BRDF lookup table for environment lighting.

Sources/SceneSprockets has no public prepare API. The only prepare functions are per-frame internals (Shadows.prepare, GPUDeformation.prepare).

Expected: an app can ask for a scene graph (or a subtree, or a set of materials) to be pre-warmed ahead of time, for example during loading, so that showing it later does not stall. Preferably async or with a completion.

Pipeline compilation, the largest cost, needs MetalSprockets#596 (still new). A prepare API without pipelines would likely change shape once #596 lands, since picking pipelines needs the view configuration (pixel formats, sample count).

Decided (2026-11-23):
- Ship a partial prepare now, or wait for MetalSprockets#596? Decision: wait, then build one async prepare(sceneGraph:renderers:configuration:) covering both.
- Cancellable? Decision: yes, through Task cancellation; no abort closure.

---

## 598: Metal libraries are not rebuilt when a shared shader header in another target changes

+++
status: open
priority: low
kind: bug
labels: area:build, effort:s
milestone: Rendering
created: 2026-11-20T06:26:17Z
updated: 2026-11-23T02:14:51Z
+++

Changing Sources/MetalSprocketsLightingShaders/include/MetalSprocketsLightingTypes.h (kLightingMaxShadowSliceCount 8 -> 32) did not rebuild the metallibs of SceneSprocketsShaders and MetalSprocketsPBRShaders, which include it. Swift used the new struct layout and the shaders the old one, so every shadow test failed.

Repro:
1. Change the size of an array in LightingShadowUniforms.
2. xcb test SceneSprockets.

Expected: the shaders that include the header are recompiled.
Actual: stale metallibs are used until a .metal file in each target is touched.

Found while fixing #299; seen again in #628, where the stale metallibs under .build/plugins/outputs/scenesprockets/ survived rebuilds and xcb clean. Workaround: delete those plugin output folders.

Root cause in MetalCompilerPlugin: the build command's inputs were only the .metal sources, so no header edit invalidated the metallib. Fixed in a local MetalCompilerPlugin commit (not pushed): headers under the target and include paths are now inputs; verified to rebuild all three shader libraries.

To do: push the MetalCompilerPlugin fix, tag 0.4.2, and bump SceneSprockets and MetalSprockets to it.

---

## 599: Info panel lacks detail and has an unpolished, non-panel layout

+++
status: closed
priority: low
kind: enhancement
labels: effort:s, area:ui
created: 2026-11-20T06:27:47Z
updated: 2026-11-22T15:57:59Z
closed: 2026-11-22T15:57:59Z
+++

Make the info panel contain more info.
Make it prettier and more panel like

- `2026-11-22T13:04:15Z`: Question 1: Which info panel: the SceneSprocketsDemo overlay, GLTFViewer inspector, or the Composer? And what extra info should it show? Recommended: SceneSprocketsDemo info overlay; add node/mesh/draw counts, frame timing and camera info
- `2026-11-22T13:05:02Z`: Answer 1: The frameworks' info panel (e.g. SceneStatisticsOverlay in SceneSprockets), not the demos.
- `2026-11-22T13:05:02Z`: Scope: framework info panel (Sources/SceneSprockets/UI/SceneStatisticsOverlay.swift), not the demo apps.
- `2026-11-22T15:57:59Z`: SceneStatisticsOverlay is a material panel: a header (fps, frame time, sparkline, chevron) that expands to Frame (fps, frame/avg/min-max, GPU, frames), Scene (nodes, meshes, triangles, vertices, lights, cameras) and timed GPU passes, plus the phase donut with the total inside the ring.

---

## 600: Alpha-masked materials do not use alpha-to-coverage with MSAA

+++
status: closed
priority: low
kind: enhancement
labels: area:renderer, effort:m
milestone: Rendering
created: 2026-11-20T06:30:55Z
updated: 2026-11-22T16:20:08Z
closed: 2026-11-22T16:20:08Z
+++

With SceneView.sceneAntialiasing(sampleCount:) or SceneGraphElement(sampleCount:) above 1, alpha-masked materials (PBR alphaMode MASK, Blinn-Phong diffuse texture alpha) still cut out with a hard edge per pixel. Their edges get no antialiasing from the extra samples.

Split out of #95.

- `2026-11-22T16:20:08Z`: PBR MASK materials draw with alpha-to-coverage (and alpha-to-one) pipelines; the shader outputs alpha sharpened to a one-pixel ramp around the cutoff, so MSAA antialiases cutout edges and one sample cuts where discard did. Blinn-Phong has no alpha-cutout path (texture alpha blends), so nothing to change there.

---

## 601: Soft particles draw as hard particles with MSAA

+++
status: closed
priority: low
kind: enhancement
labels: area:renderer, effort:m
milestone: Rendering
created: 2026-11-20T06:30:55Z
updated: 2026-11-22T16:22:08Z
closed: 2026-11-22T16:22:08Z
+++

With sceneAntialiasing(sampleCount:) above 1, SceneFramePlan turns off the soft particle pass (it would need to reload the multisampled color after a depth copy). Soft particles are then drawn in the scene pass like hard particles, so they clip sharply against geometry.

Split out of #95.

- `2026-11-22T16:22:08Z`: SceneGraphElement/SceneView sampleCount no longer disables the soft particle pass: the scene pass already resolves color and depth into the view's single-sample targets, which the particle pass loads. Only a multisampled view target (resolve texture on the view's attachment) still falls back to hard particles.

---

## 602: Ambient light cannot be a scene node

+++
status: closed
priority: low
kind: feature
labels: area:renderer, effort:m, lighting
milestone: Rendering
created: 2026-11-21T01:58:35Z
updated: 2026-11-22T17:15:53Z
closed: 2026-11-22T17:15:53Z
+++

Light.Kind has directional, point and spot only. Ambient light is a renderer setting (BlinnPhongMaterialRenderer.ambientLightColor) rather than a light node like SCNLight's .ambient type, so it cannot be animated, archived with the scene, or masked by category like other lights. PBR and ShaderMaterial have no constant ambient term.

Split out of #86.

- `2026-11-22T13:04:15Z`: Related: #532 (ambient/irradiance probes).
- `2026-11-22T17:15:53Z`: Light.Kind.ambient; RenderContext.ambientLight sums a batch's ambient lights (so light category masks apply) and lightingLights leaves them out; Blinn-Phong adds it to ambientLightColor, PBR adds a diffuse ambient term (PBRLighting.ambientLight, occluded like IBL), ShaderMaterialLighting.ambientLight (used by lit). No shadows. Demo/Composer handle the case.

---

## 603: Deep node hierarchies overflow the stack in SceneGraph

+++
status: closed
priority: high
kind: bug
labels: area:scenegraph, crash, effort:m
created: 2026-11-21T02:14:42Z
updated: 2026-11-22T14:53:22Z
closed: 2026-11-22T14:53:22Z
+++

Importing a glTF whose node hierarchy is a chain about 64 levels deep crashes with EXC_BAD_ACCESS (stack overflow) in a debug build when run on a Swift Testing thread. SceneGraph walks the hierarchy recursively in several places (Node.attach, SceneGraph.traverse, childNode(withLabel:), and others).

Repro (debug build, Swift Testing test):
1. Write a .gltf with 64 nodes, each the only child of the previous, the last holding a mesh.
2. GLTFAsset(url:).importScene().

Expected: the scene imports. Actual: crash in SceneGraph.Node.init / getCache with EXC_BAD_ACCESS code 2 on a stack address. 48 levels works.

The glTF loader itself accepts up to 1024 levels (found while working on #563).

- `2026-11-22T14:53:22Z`: Fixed: traverse/visit, childNode, attach, detach, subtreeBounds and the slider sweep walk with explicit stacks. Regression test imports a 1024-deep chain.

---

## 604: Instanced meshes still cost one mesh entry, frustum test and model-matrix gather per copy each frame

+++
status: open
priority: low
kind: enhancement
labels: area:scenegraph, effort:l
milestone: Rendering
created: 2026-11-22T15:31:03Z
updated: 2026-11-23T02:16:06Z
+++

Node.Content.instancedMesh (#135) removes the node, entity, traversal and world-transform cost of one node per copy, but the scene graph still expands it into one MeshEntry per copy and submesh. Each frame the renderers then cull every copy's entry on its own and gather one model matrix per copy before grouping the copies back into an instanced draw. For thousands of copies the CPU cost per frame still grows with the copy count, unlike SCNGeometry with an instance buffer or EXT_mesh_gpu_instancing, where one draw carries the whole instance buffer.

Related gaps in the first cut:
- glTF EXT_mesh_gpu_instancing is still imported as child nodes, not as an instanced mesh.
- Physics bodies (convex hull, mesh shapes) and subdivision ignore instanced meshes.
- No per-instance colors.

A fix changes MeshEntry for every renderer (Blinn-Phong, PBR, Toon, ShaderMaterial, shadows, culling, hit testing, BVH): an instanced mesh would become one entry per submesh carrying all instance transforms, so meshEntries() would no longer return one entry per copy.

---

## 605: Hit testing never hits line or point primitives

+++
status: closed
priority: low
kind: enhancement
labels: area:scenegraph, effort:s
created: 2026-11-22T16:12:40Z
updated: 2026-11-22T20:22:31Z
closed: 2026-11-22T20:22:31Z
+++

SceneGraph.hitTest skips submeshes whose primitive type is .line, .lineStrip or .point, so wireframe helpers, curves and point clouds can never be picked. SceneKit-style picking of lines and points needs a distance tolerance (in world units or screen points), which HitTestOptions does not have. Split from #405.

- `2026-11-22T20:22:31Z`: Added HitTestOptions.lineAndPointTolerance (world units). Line, line strip and point submeshes are hit when the ray passes within it; entries whose zero-thickness bounds the ray just misses are still tested. Test: hitTestHitsLinesAndPointsWithinTolerance.

---

## 606: autoExposureBrightensDarkScene fails

+++
status: closed
priority: medium
kind: bug
labels: area:renderer, area:testing, effort:s
created: 2026-11-22T16:14:54Z
updated: 2026-11-22T20:19:42Z
closed: 2026-11-22T20:19:42Z
+++

AutoExposureTests.autoExposureBrightensDarkScene fails in most full runs since the dependency update to MetalSprockets 0.3.9/0.3.10 (2026-11-22), also on a clean working copy:

Expectation failed: last > first + 20 (AutoExposureTests.swift:53)

It passed in some earlier full runs the same day, so it may be timing-dependent.

- `2026-11-22T20:19:42Z`: Root cause: metering is read back 3 frames late, and the test's 1000 stops/s moved ~1.5 stops per frame, so exposure oscillated between ~0.84 and 16 and the end value depended on timing. AutoExposure now records the exposure each slot was drawn with and takes the change since then off the error (latency compensation). New test autoExposureSettlesWithLatentMetering fails before the fix (overshoot) and passes after.

---

## 607: Splines cannot be placed in the scene as nodes, and no constraint follows a path

+++
status: closed
priority: low
kind: feature
labels: area:scenegraph, effort:m
created: 2026-11-22T17:19:47Z
updated: 2026-11-22T20:49:51Z
closed: 2026-11-22T20:49:51Z
+++

SceneGraph.Spline and Action.follow(_:duration:orientsToPath:) (#407) move a node along a curve given in code. A spline still cannot be a node in the scene (visible and editable like a light or camera, saved in archives, moved with its node), and Constraint has no follow-path kind that keeps a node at a fraction along a path node. #81 (extruded Bézier path shape) could share the type. Split from #407.

- `2026-11-22T20:49:51Z`: Node.path (Spline in node space, moves with the node, archived), Constraint.followPath(_:fraction:orientsToPath:) (archived), EditorGizmos .paths drawing and click-picking. Control-point editing split to #619. #81 (extruded Bezier shape) can use Node.path/Spline but was not touched.

---

## 608: glTF benchmarks do not cover variant switching, the environment background, or GPU-bound resolutions

+++
status: closed
priority: low
kind: task
labels: area:performance, area:testing, effort:s, gltf
created: 2026-11-22T17:36:41Z
updated: 2026-11-22T20:56:07Z
closed: 2026-11-22T20:56:07Z
+++

After #558 the ms-gltf-render bench suite covers morph targets, material lobes, point/line primitives, many lights, many textures and load time. Still not measured:
- KHR_materials_variants switching and node visibility changes during a run (e.g. MaterialsVariantsShoe switching each frame);
- the environment background (--background) and the transmission pre-pass at larger sizes;
- a second, GPU-bound resolution (4K) and GPU-heavy rather than CPU-heavy scenes.
Split from #558.

- `2026-11-22T20:56:07Z`: Added bench scenes: MaterialsVariantsShoe (switches KHR_materials_variants each frame), CubeVisibility (animated KHR_node_visibility), Sponza-4K, TransmissionTest-4K-bg and FlightHelmet-4K-bg (4K, environment background, transmission pre-pass). Scenes can now override the size and show the background. Baselines recorded for the new scenes on Mac17,6. No unit test: the bench needs the downloaded sample assets and a Release build; verified by running it.

---

## 609: MaterialX node graphs are not evaluated

+++
status: closed
priority: low
kind: feature
labels: area:materials, effort:l
created: 2026-11-22T18:08:09Z
updated: 2026-11-22T20:53:33Z
closed: 2026-11-22T20:53:33Z
+++

MaterialXDocument (#528) loads standard_surface and UsdPreviewSurface materials with constant inputs and image textures (directly, through nodegraph outputs, or behind a normalmap node). Any other node feeding a shader input (math such as add/multiply, mix, procedural noise, texcoord transforms, extract/swizzle, image nodes with UV scale/offset inputs) is not evaluated: the input keeps the shader's default and a warning is reported. Images on inputs without a texture slot (opacity, coat, sheen, transmission, specular) are also ignored. Other surface shaders (open_pbr_surface, gltf_pbr) are skipped. Split from #528.

- `2026-11-22T19:59:11Z`: Related: #526, #527 (material shader graphs).
- `2026-11-22T20:53:33Z`: Constant math nodes are folded (add, subtract, multiply, divide, min, max, power, mix, clamp, invert, extract, combine2-4, constant, convert, dot), interfacename inputs followed, image x constant becomes a textured factor; gltf_pbr and open_pbr_surface load. OpenPBR emission_luminance maps 1000 nits to factor 1 (a guess, not a physical conversion). Per-pixel nodes and images on inputs without texture slots split to #620.

---

## 610: Keynote has no slide for physics joints, characters, triggers and buoyancy

+++
status: closed
priority: low
kind: task
labels: area:demo, effort:s
created: 2026-11-22T19:47:47Z
updated: 2026-11-22T20:12:57Z
closed: 2026-11-22T20:12:57Z
+++

The keynote's only physics slide is the dice tray. It does not show physics joints (#432), the character controller (#433), trigger bodies (#411), contact reporting with impact strength (#423, #430), buoyancy (#436), axis locks (#414) or physics debug drawing (#431).

- `2026-11-22T20:12:57Z`: Added the More Physics keynote slide: joints, buoyancy, axis locks, triggers, contact impulse, character controller, physics debug drawing.

---

## 611: Keynote has no slide for clustered lighting with many lights

+++
status: closed
priority: low
kind: task
labels: area:demo, effort:s
created: 2026-11-22T19:47:48Z
updated: 2026-11-22T21:03:07Z
closed: 2026-11-22T21:03:07Z
+++

Clustered light assignment (#519) is only shown by the standalone Many Lights demo. The keynote has no slide with many lights. Related: #443 (standalone demos outside the keynote).

- `2026-11-22T19:59:11Z`: Related: #514 (clustered lighting).
- `2026-11-22T21:03:07Z`: Added a Many Lights keynote slide after Lights: 400 short-range point lights (300 on by default) drifting over a tilted floor of pillars, with Swarm Size/Range/Speed controls. Every light lights the whole slide, so its batches keep the clusters. Test: manyLightsSlideIsClustered. Inserting the slide moves later slides along +X, which changes the Particles slide's world-space smoke; the keynote-particles golden was re-recorded.

---

## 612: Keynote has no slide for paths and splines

+++
status: closed
priority: low
kind: task
labels: area:demo, effort:s
created: 2026-11-22T19:47:48Z
updated: 2026-11-22T21:06:12Z
closed: 2026-11-22T21:06:12Z
+++

Spline nodes and the follow-path constraint (#407, #607) are not shown in the keynote.

- `2026-11-22T21:06:12Z`: Added a Paths keynote slide after Constraints: a closed spline on a turning, tilted Track node (shown with dots), four cars kept on it by followPath constraints with orientsToPath, and a ball running Action.follow along an arc. Car Speed and Track Spin controls. Test: pathsSlideCarsFollowTheTrack. keynote-particles golden re-recorded (the slide moved along X).

---

## 613: Keynote Fog slide does not show volumetric fog

+++
status: closed
priority: low
kind: task
labels: area:demo, effort:s
created: 2026-11-22T19:47:48Z
updated: 2026-11-22T21:11:35Z
closed: 2026-11-22T21:11:35Z
+++

The Fog slide shows distance fog only. Volumetric fog with light beams and shadow shafts (SceneGraph.Fog.scattering, #540) is only reachable through a toggle in the standalone Shadows demo.

- `2026-11-22T21:11:35Z`: The Fog slide now adds volumetric fog (Fog.scattering) on top of the distance fog: the moon sits low behind the pillars, shadows are on for the slide, and the pillars' shadows darken the lit haze. Volumetric Fog toggle and Fog Density slider. The fill light was dimmed because every light scatters in the fog. Test: fogSlideShowsVolumetricFog. At the 320x200 test render the shafts are subtle; the haze and its shadowed regions are clear.

---

## 614: Keynote Performance slide does not show explicit instancing

+++
status: closed
priority: low
kind: task
labels: area:demo, effort:s
created: 2026-11-22T19:47:48Z
updated: 2026-11-22T21:15:11Z
closed: 2026-11-22T21:15:11Z
+++

Explicit instancing (Node.Content.instancedMesh, #135) is not shown in the keynote's Performance slide.

- `2026-11-22T21:15:11Z`: Performance slide: an Explicit Instancing toggle swaps the crate nodes for three instancedMesh nodes (one per material) that hold every crate's transform; the wave and Crate Grid size still apply, and the label says which mode is on. Code panel shows .instancedMesh. Test: performanceSlideExplicitInstancingDrawsTheSameCrates. keynote-performance golden re-recorded (code panel only).

---

## 615: Keynote Materials slide does not show parallax occlusion mapping

+++
status: closed
priority: low
kind: task
labels: area:demo, effort:s
created: 2026-11-22T19:47:48Z
updated: 2026-11-22T21:19:47Z
closed: 2026-11-22T21:19:47Z
+++

Parallax occlusion mapping (#537) is not shown in the keynote.

- `2026-11-22T21:19:47Z`: Materials slide: a swinging brick tile on the right with a generated height map and parallaxDepth 0.06 (BlinnPhongSceneMaterial.heightMap), labelled Parallax; the grid moved left to make room. Notes and code panel mention it. Test: materialsSlideHasParallaxTile. keynote-materials golden re-recorded.

---

## 616: Keynote Lights slide does not show ambient light nodes

+++
status: closed
priority: low
kind: task
labels: area:demo, effort:s
created: 2026-11-22T19:47:49Z
updated: 2026-11-22T21:21:47Z
closed: 2026-11-22T21:21:47Z
+++

Ambient light as a scene node (Light.Kind.ambient, #602) is not shown in the keynote's Lights slide.

- `2026-11-22T21:21:47Z`: Lights slide: a faint blue ambient light node (Light type .ambient, intensity 0.15) with an Ambient Light slider; notes and code panel mention it. Test: lightsSlideHasAmbientLightNode.

---

## 617: Keynote Gizmos slide does not show the editor gizmos

+++
status: closed
priority: low
kind: task
labels: area:demo, effort:s
created: 2026-11-22T19:47:49Z
updated: 2026-11-22T21:27:27Z
closed: 2026-11-22T21:27:27Z
+++

The editor gizmos (grid, axes, light and camera icons, bounds; #406) are not shown in the keynote's Gizmos slide.

- `2026-11-22T21:27:27Z`: Gizmos slide shows the editor gizmos (grid, axes, light icons, selection bounds) with an Editor Gizmos toggle; a spot light was added so both icon kinds show. DemoScene gained editorGizmos/editorGridTransform, drawn by SceneDemoView through sceneDecorations and by DemoSnapshot. EditorGizmos.shapes/element gained gridTransform so the grid sits at the slide instead of the world origin. Tests: gizmosSlideShowsEditorGizmos, gridTransformMovesGridAndAxes. At small render sizes the 48-point light icons are large.

---

## 618: Keynote glTF & Model I/O slide does not mention MaterialX

+++
status: closed
priority: low
kind: task
labels: area:demo, effort:s
created: 2026-11-22T19:47:49Z
updated: 2026-11-22T21:31:31Z
closed: 2026-11-22T21:31:31Z
+++

MaterialX loading (MaterialXDocument, #528) is not shown in the keynote. The demo has no sample .mtlx asset.

- `2026-11-22T21:31:31Z`: Added DemoAssets/Materials.mtlx (standard_surface gold, open_pbr_surface car paint with a small node graph, gltf_pbr jade) and three spheres beside the pedestal on the glTF & Model I/O slide, loaded with SceneSprocketsMaterialX; notes and code panel mention it. Test: gltfSlideShowsMaterialXMaterials (file loads without warnings, three spheres). keynote-gltf golden re-recorded.

---

## 619: Path control points cannot be edited in the editor

+++
status: closed
priority: low
kind: enhancement
labels: area:scenegraph, effort:m
created: 2026-11-22T20:49:48Z
updated: 2026-11-23T01:28:52Z
closed: 2026-11-23T01:28:52Z
+++

EditorGizmos draws Node.path curves (#607) and clicking one selects its node, so the whole path can be moved with the transform gizmo. The individual control points cannot be selected or dragged, so a path's shape can only be changed in code. Split from #607.

- `2026-11-23T01:28:52Z`: PathPointGizmo (SceneSprocketsGizmos): square handles on a node's path points; dragging one moves the point in the camera-facing plane and writes a new path. ManipulatorGroup lets SceneView use it with the TransformGizmo (the first manipulator to claim a drag gets it). Composer: draws paths, adds point handles for the selected node with a path, one undo step per drag. Points cannot be added or removed yet. Tests: pathPointGizmoMovesAPoint, manipulatorGroupGivesTheDragToTheFirstThatClaimsIt, pathPointDragIsUndoable. Not tried by hand in the Composer.

---

## 620: MaterialX nodes that need per-pixel evaluation are ignored

+++
status: closed
priority: low
kind: feature
labels: area:materials, effort:l
milestone: Assets-and-Materials
created: 2026-11-22T20:53:29Z
updated: 2026-11-23T18:06:28Z
closed: 2026-11-23T18:06:28Z
+++

MaterialXDocument folds math nodes on constants and image-times-constant (#609), but nodes that need per-pixel evaluation still fall back to the shader input's default with a warning: procedural patterns (noise2d, noise3d, fractal3d, cellnoise, ramps), texcoord and texture-coordinate transforms (image uvtiling/uvoffset, place2d, texcoord), and math on images other than multiplying by a constant (mix of two images, add, swizzle/extract of an image). Images on inputs PBRSceneMaterial has no texture slot for (opacity, coat, sheen/fuzz, transmission, specular) are also ignored. Split from #609.

Possible approach: map image uvtiling/uvoffset and place2d to the PBR texture transforms; bake texcoord-only graphs (noise2d, cellnoise2d, ramps, math on images) into a texture on the CPU at load; 3D-position nodes (noise3d, fractal3d) cannot be baked that way.

- `2026-11-23T17:40:35Z`: Tracked by #665, #666, #667 (adopt MetalSprocketsMaterialX).
- `2026-11-23T18:06:28Z`: Per-pixel nodes now run through stitched surface functions (#667). Nodes MetalSprocketsMaterialX has no Metal implementation for still fall back with a warning; those gaps are tracked in that repo.

---

## 621: Frame statistics panel is hard to read: GPU pass rows wrap one letter per line, collapsed bar spans the whole window

+++
status: closed
priority: low
kind: bug
labels: area:ui, effort:s
created: 2026-11-22T22:59:50Z
updated: 2026-11-23T00:50:48Z
closed: 2026-11-23T00:50:48Z
+++

The SceneView statistics panel (Sources/SceneSprockets/UI/SceneStatisticsOverlay.swift, shown with sceneStatistics) has layout problems, seen in the demo app on macOS (screenshots from 2026-11-22):

Expanded panel, GPU passes section:
- Pass names and times wrap one or two characters per line ("P r e - P a …", "0 . 5 1 m s"), so the section is several times taller than the rest of the panel and unreadable.
- The passes are laid out side by side in a squeezed grid instead of one row per pass.
- The same label appears many times (six "Simulate" entries) with no way to tell them apart.
- "Pre-Pass" is truncated to "Pre-Pa…".

Collapsed panel:
- The bar stretches across the full window width, with the fps text at the far left and the sparkline and disclosure chevron at the far right, leaving a wide empty gap.

Expected: one readable row per pass with name and time, distinguishable repeated passes, and a collapsed bar sized to its content.

Steps:
1. Run the demo app (scenesprockets-demos) and open a demo with particles, e.g. the keynote.
2. Turn on statistics and expand the panel.
3. Look at the GPU passes section; collapse the panel and look at the bar.

- `2026-11-23T00:50:48Z`: Fixed in the working-copy commit for #621-#626 (see commit message).

---

## 622: Keynote MaterialX spheres sit on the glTF & Model I/O slide instead of their own slide

+++
status: closed
priority: low
kind: task
labels: area:demo, effort:s
created: 2026-11-22T23:01:40Z
updated: 2026-11-23T00:50:48Z
closed: 2026-11-23T00:50:48Z
+++

The three MaterialX spheres (gold standard_surface, blue open_pbr_surface car paint, jade gltf_pbr from DemoAssets/Materials.mtlx, added in #618) are placed beside the pedestal on the keynote's glTF & Model I/O slide, where they look unrelated to the plant and pedestal.

## Proposed fix (per schwa)
Give MaterialX its own keynote slide, and remove the spheres from the glTF & Model I/O slide.

- `2026-11-23T00:50:48Z`: Fixed in the working-copy commit for #621-#626 (see commit message).

---

## 623: Keynote Materials slide shows a large "Parallax" label under the brick tile

+++
status: closed
priority: low
kind: task
labels: area:demo, effort:xs
created: 2026-11-22T23:03:19Z
updated: 2026-11-23T00:50:48Z
closed: 2026-11-23T00:50:48Z
+++

The parallax brick tile added to the keynote's Materials slide in #615 has a gray "Parallax" title under it (addTitle in addParallaxTile, KeynoteDemo.swift). None of the other materials on the slide are labelled, so the text stands out and draws attention away from the grid.

## Proposed fix (per schwa)
Remove the "Parallax" text.

- `2026-11-23T00:50:48Z`: Fixed in the working-copy commit for #621-#626 (see commit message).

---

## 624: Keynote More Physics slide: objects lose their materials after the first run

+++
status: closed
priority: low
kind: bug
labels: area:demo, effort:s
created: 2026-11-22T23:03:49Z
updated: 2026-11-23T00:50:48Z
closed: 2026-11-23T00:50:48Z
+++

On the keynote's More Physics slide (#610), the objects look right the first time the slide runs, but their materials vanish after that.

Steps:
1. Run the demo app and open the keynote.
2. Go to the More Physics slide and watch it run.
3. Wait for the slide to restart (it restarts every 12 seconds), press Restart Physics, or leave the slide and come back.

Expected: the chain, crates, ball and character keep their colors on every run.
Actual: the objects' materials vanish after the first run.

- `2026-11-23T00:50:48Z`: Fixed in the working-copy commit for #621-#626 (see commit message).

---

## 625: Keynote More Physics slide: the character capsule gets stuck on the step

+++
status: closed
priority: low
kind: bug
labels: area:demo, effort:s
created: 2026-11-22T23:03:49Z
updated: 2026-11-23T00:50:48Z
closed: 2026-11-23T00:50:48Z
+++

On the keynote's More Physics slide (#610), the walking character (a capsule using the physics character controller) should walk back and forth and climb over the orange step. It gets stuck on the step instead.

Steps:
1. Run the demo app and open the keynote.
2. Go to the More Physics slide.
3. Watch the character walk toward the step.

Expected: the character climbs the step and keeps walking between the ends of its path.
Actual: the character gets stuck at the step.

- `2026-11-23T00:50:48Z`: Fixed in the working-copy commit for #621-#626 (see commit message).

---

## 626: Keynote Gizmos slide shows every transform gizmo mode on the center box only

+++
status: closed
priority: low
kind: task
labels: area:demo, effort:s
created: 2026-11-22T23:04:21Z
updated: 2026-11-23T00:50:48Z
closed: 2026-11-23T00:50:48Z
+++

The keynote's Gizmos slide has three objects (sphere, box, cone), but the transform gizmo is only ever on the center box. Its mode cycles through translate, rotate and scale over time, so only one gizmo kind is visible at a time and the other two objects never get one.

## Proposed fix (per schwa)
Put one gizmo on each object (one per mode), shown at the same time, instead of cycling the modes on the box.

- `2026-11-23T00:50:48Z`: Fixed in the working-copy commit for #621-#626 (see commit message).

---

## 627: Keynote Fog slide shows distance fog and volumetric fog together, which causes problems

+++
status: closed
priority: low
kind: task
labels: area:demo, effort:s
created: 2026-11-23T00:39:35Z
updated: 2026-11-23T01:25:15Z
closed: 2026-11-23T01:25:15Z
+++

Since #613, the keynote's Fog slide applies distance fog (Fog Start / Fog End) and volumetric fog (Fog.scattering, Volumetric Fog toggle and Fog Density) at the same time on the same pillars. The two together cause problems on the slide.

## Proposed fix (per schwa)
Show only volumetric fog on the Fog slide.

- `2026-11-23T01:25:15Z`: Fog slide is volumetric fog only: distance fog alpha 0, Fog Start/End and the Volumetric Fog toggle removed (Fog toggle and Fog Density remain); the density eases in with the transition. Notes and code panel updated. Tests: fogSlideShowsVolumetricFog (distance fog amount 0), keynoteFogFadesInDuringTransition now checks the density easing. The haze also covers the title and code panel, which are in the scene.

---

## 628: Many Lights keynote slide shows rectangular tiles where lighting cuts off

+++
status: closed
priority: medium
kind: bug
labels: area:renderer, lighting, effort:s
created: 2026-11-23T00:42:41Z
updated: 2026-11-23T01:01:21Z
closed: 2026-11-23T01:01:21Z
+++

On the keynote's Many Lights slide (#611), the lit floor and pillars show hard-edged rectangular blocks: inside a block the colored point lights are missing or different from the neighboring block, so lighting changes abruptly along straight screen-aligned edges. The pillars are cut across horizontally at the same edges. Screenshot from 2026-11-22 (macOS demo app, 120 fps).

The blocks line up with a screen-space grid, which looks like the light clusters used from 16 lights on (#519, 16 x 9 x 24 grid). Not verified.

Steps:
1. Run the demo app (scenesprockets-demos) and open Introduction to SceneSprockets.
2. Pick the Many Lights slide (defaults: Swarm Size 300, Swarm Range 1.6).
3. Look at the floor and the near pillars.

Expected: smooth lighting with no visible tile edges, as with clustering off.
Actual: rectangular tiles with missing or different lighting.

- `2026-11-23T01:01:21Z`: Cause: a light cluster holds at most 63 lights; with ~300 short-range lights some clusters reached more and the rest were dropped, so whole screen tiles lost lights. Now the assignment pass records the true count and Lighting::lightList shades every light for an overfull cluster. Tests: overfullClustersStillShadeEveryLight (400/576 lights differed by 11/171 before, match after) and manyLightsSlideClusteringMatchesEveryLight (the keynote slide, clustered vs unclustered: max difference 0).

---

## 629: Keynote code panels run past the edges of the view on several slides

+++
status: closed
priority: low
kind: bug
labels: area:demo, effort:s
milestone: Demo
created: 2026-11-23T00:48:41Z
updated: 2026-12-01T21:31:16Z
closed: 2026-12-01T21:31:16Z
+++

In the demo app the scene view extends under the sidebar and inspector, so every demo is framed for the full window width and the edges of the scene are hidden behind the panels. On the keynote this cuts off code panels and slide content (seen on the Many Lights slide, 2026-11-22). Hiding the sidebar and inspector shows the whole slide; at the keynote's own camera every code panel fits the view.

Steps:
1. Run the demo app (scenesprockets-demos) and open Introduction to SceneSprockets.
2. Go to the Many Lights slide with the sidebar and inspector shown.

Expected: the slide and its code panel fit the visible area between the panels.
Actual: the slide is framed for the whole window; its edges and the ends of code lines are hidden under the panels.

Open question: should the scene view stop at the sidebar's and inspector's edges, for every demo? Proposed: yes. Related: #630.

- `2026-12-01T21:20:48Z`: SceneDemoView on macOS now ignores only the vertical safe area, so the scene should stop at the sidebar and inspector. Builds and tests pass; needs a visual check before closing.
- `2026-12-01T21:31:16Z`: Verified by user: Many Lights slide fits between sidebar and inspector.

---

## 630: Keynote code samples are drawn as textured planes in the 3D scene

+++
status: closed
priority: low
kind: enhancement
labels: area:demo, effort:m
milestone: Demo
created: 2026-11-23T01:46:29Z
updated: 2026-11-23T14:08:29Z
closed: 2026-11-23T14:08:29Z
+++

Each keynote slide's code sample is a SwiftUI snapshot rendered into a texture and shown on a plane in the scene (CodePanel, KeynoteDemo.addCode). Because it is scene geometry:
- Scene effects apply to it: the Fog slide's volumetric haze covers it (#627), and lighting and post-processing can too.
- It is framed with the slide, so it can be hidden under the sidebar and inspector or run past the visible area (#629).
- The text is a fixed-resolution image, so it is not selectable or copyable, and gets soft when the camera is close.

## Proposed fix (per schwa)
Use a text view for the source code instead of a textured plane. Related: #629.

- `2026-11-23T03:00:51Z`: Question 1 (design): Where should the keynote's code text view go? Recommended: A SwiftUI overlay at the bottom of the scene view, shown only for the keynote; remove the panels from the scene and re-record the keynote goldens (they would no longer show code). Alternatives: the inspector, or the presenter notes window.
- `2026-11-23T13:35:31Z`: Answer 1: Yes overlay.

---

## 631: Screen-space ambient occlusion is not blurred

+++
status: open
priority: low
kind: enhancement
labels: area:renderer, effort:s
milestone: Rendering-2
created: 2026-11-23T02:28:04Z
updated: 2026-11-23T12:30:08Z
+++

SceneGraph.postProcessing's SSAO is unblurred, so the occlusion is noisy. A blur pass does not depend on the HDR path. Split from #45.

---

## 632: SCNText's chamfer, flatness, container frame and wrapping are missing

+++
status: open
priority: low
kind: enhancement
labels: area:scenegraph, effort:m
milestone: Physics-and-Scene
created: 2026-11-23T02:28:07Z
updated: 2026-11-23T12:30:08Z
+++

Text shapes (Shape.text) have no chamfer, flatness, container frame or wrapping, which SCNText has. Split from #80. See docs/SceneKitComparison.md.

---

## 633: PBR element tree overflows Swift Testing's 512 KB stack in debug builds when frame structs grow

+++
status: open
priority: medium
kind: bug
labels: area:renderer, effort:m
created: 2026-11-23T03:12:31Z
updated: 2026-11-23T12:30:08Z
+++

While adding 512 bytes to LightingShadowUniforms (#88), MetalSprocketsGLTFMeshoptTests (and the GLTF and BasisU test bundles) crashed with EXC_BAD_ACCESS in ___chkstk_darwin, deep in MetalSprockets' TreeReconciler recursion through PBRRenderer.body (FrameDrawBuilder). Boxing PBRFrameBindings.shadow avoided it, but the recursion is close to the cooperative thread stack limit in debug builds, so any further growth of value types held along that path can crash tests again.

---

## 634: Shadow mask pass is skipped in stereo

+++
status: closed
priority: low
kind: feature
labels: area:renderer, effort:m, subtask
milestone: Rendering
created: 2026-11-23T03:12:45Z
updated: 2026-11-23T04:22:40Z
closed: 2026-11-23T04:22:40Z
+++

Part of #382: in visionOS immersive (stereo) rendering this screen-space pass does not run for either eye. It needs texture2d_array targets (one slice per eye) and per-eye view-projections. Testable on macOS with layered offscreen targets, like StereoRenderTests.

---

## 635: Fog pass is skipped in stereo

+++
status: open
priority: low
kind: feature
labels: area:renderer, effort:m, subtask
milestone: Rendering
created: 2026-11-23T03:12:45Z
updated: 2026-11-23T03:12:48Z
+++

Part of #382: in visionOS immersive (stereo) rendering this screen-space pass does not run for either eye. It needs texture2d_array targets (one slice per eye) and per-eye view-projections. Testable on macOS with layered offscreen targets, like StereoRenderTests.

---

## 636: Ambient occlusion is skipped in stereo

+++
status: open
priority: low
kind: feature
labels: area:renderer, effort:m, subtask
milestone: Rendering
created: 2026-11-23T03:12:45Z
updated: 2026-11-23T03:12:48Z
+++

Part of #382: in visionOS immersive (stereo) rendering this screen-space pass does not run for either eye. It needs texture2d_array targets (one slice per eye) and per-eye view-projections. Testable on macOS with layered offscreen targets, like StereoRenderTests.

---

## 637: Color adjustment and auto exposure are skipped in stereo

+++
status: open
priority: low
kind: feature
labels: area:renderer, effort:m, subtask
milestone: Rendering
created: 2026-11-23T03:12:45Z
updated: 2026-11-23T03:12:48Z
+++

Part of #382: in visionOS immersive (stereo) rendering this screen-space pass does not run for either eye. It needs texture2d_array targets (one slice per eye) and per-eye view-projections. Testable on macOS with layered offscreen targets, like StereoRenderTests.

---

## 638: Soft particles have no scene depth in stereo

+++
status: open
priority: low
kind: feature
labels: area:renderer, effort:m, subtask
milestone: Rendering
created: 2026-11-23T03:12:45Z
updated: 2026-11-23T03:12:48Z
+++

Part of #382: in visionOS immersive (stereo) rendering this screen-space pass does not run for either eye. It needs texture2d_array targets (one slice per eye) and per-eye view-projections. Testable on macOS with layered offscreen targets, like StereoRenderTests.

---

## 639: Selection outline has no stereo path

+++
status: open
priority: low
kind: feature
labels: area:renderer, effort:m, subtask
milestone: Rendering
created: 2026-11-23T03:12:46Z
updated: 2026-11-23T03:12:48Z
+++

Part of #382: in visionOS immersive (stereo) rendering this screen-space pass does not run for either eye. It needs texture2d_array targets (one slice per eye) and per-eye view-projections. Testable on macOS with layered offscreen targets, like StereoRenderTests.

---

## 640: No HDR scene path and no bloom

+++
status: closed
priority: low
kind: feature
labels: area:renderer, effort:l, subtask
milestone: Rendering-2
created: 2026-11-23T03:45:46Z
updated: 2026-11-23T04:31:43Z
closed: 2026-11-23T04:31:43Z
+++

Part of #45. Each renderer tone-maps into the 8-bit view, so there is no bloom. Decided in #45: when bloom is on, draw the scene linear (outputIsLinear) into an rgba16Float target, then run bloom (bright pass and blur chain) and tone mapping as post passes into the view; the default path stays as today.

---

## 641: No depth of field

+++
status: open
priority: low
kind: feature
labels: area:renderer, effort:m, subtask
milestone: Rendering-2
created: 2026-11-23T03:45:46Z
+++

Part of #45. Cameras have no depth of field (SCNCamera wantsDepthOfField, focusDistance, fStop). Runs on the linear HDR target from #640.

---

## 642: No motion blur

+++
status: open
priority: low
kind: feature
labels: area:renderer, effort:m, subtask
milestone: Rendering-2
created: 2026-11-23T03:45:46Z
+++

Part of #45. Cameras have no motion blur (SCNCamera motionBlurIntensity). Needs per-pixel velocity (#510) and the HDR target from #640.

---

## 643: Built-in materials have no indirect-light input for probes and lightmaps

+++
status: open
priority: low
kind: feature
labels: area:renderer, effort:l, lighting
created: 2026-11-23T04:11:32Z
updated: 2026-11-23T04:14:39Z
+++

Split from #512 (part b). Add-ons cannot contribute indirect lighting to Blinn-Phong and PBR. Decided in #512: a fixed indirect-light input (an irradiance texture or SH buffer per draw) that probes (#532) and lightmaps (#535) fill, not shader code injection.

---

## 644: Keynote has no slide for projected decals

+++
status: closed
priority: low
kind: enhancement
labels: area:demo, effort:s
milestone: Demo
created: 2026-11-23T12:27:33Z
updated: 2026-11-23T12:39:26Z
closed: 2026-11-23T12:39:26Z
+++

Projected decals (#397) are not shown in the keynote. A slide could project a texture (for example a road marking or footprints) onto a floor and a step, with a code panel.

---

## 645: Keynote has no slide for planar reflections

+++
status: closed
priority: low
kind: enhancement
labels: area:demo, effort:s
milestone: Demo
created: 2026-11-23T12:27:33Z
updated: 2026-11-23T12:43:48Z
closed: 2026-11-23T12:43:48Z
+++

Planar reflections (#531) are not shown in the keynote. A slide could put a mirror-smooth PBR floor with Node.planarReflector under moving objects, with a code panel.

---

## 646: Keynote has no slide for subsurface scattering

+++
status: closed
priority: low
kind: enhancement
labels: area:demo, effort:s
milestone: Demo
created: 2026-11-23T12:27:33Z
updated: 2026-11-23T12:53:11Z
closed: 2026-11-23T12:53:11Z
+++

Subsurface scattering (#538) is not shown in the keynote. A slide could compare a plain PBR sphere and a skin- or wax-like one lit from the side, with a code panel.

---

## 647: Keynote has no slide for stochastic transparency

+++
status: closed
priority: low
kind: enhancement
labels: area:demo, effort:s
milestone: Demo
created: 2026-11-23T12:27:33Z
updated: 2026-11-23T12:57:33Z
closed: 2026-11-23T12:57:33Z
+++

Stochastic transparency (#539) is not shown in the keynote. A slide could show many overlapping see-through cards or foliage drawn with BlendMode.stochastic next to sorted blending, with a code panel.

---

## 648: Keynote has no slide for per-light shadow settings

+++
status: closed
priority: low
kind: enhancement
labels: area:demo, effort:s
milestone: Demo
created: 2026-11-23T12:27:33Z
updated: 2026-11-23T13:01:40Z
closed: 2026-11-23T13:01:40Z
+++

Per-light shadow settings (#88) are not shown in the keynote: cascaded shadows for a directional light over a long scene, and per-light resolution and bias. A slide could show a long row of objects with and without cascades, with a code panel.

---

## 649: Keynote has no slide for bloom

+++
status: closed
priority: low
kind: enhancement
labels: area:demo, effort:s
milestone: Demo
created: 2026-11-23T12:27:33Z
updated: 2026-11-23T13:08:27Z
closed: 2026-11-23T13:08:27Z
+++

Bloom and the HDR path (#640) are not shown in the keynote. A slide could show bright emissive objects with PostProcessing.bloom and controls for threshold and intensity, with a code panel.

---

## 650: Area lights are missing shadows and full shading

+++
status: open
priority: low
kind: enhancement
labels: area:renderer, effort:m
created: 2026-11-23T12:29:09Z
+++

Follow-up to #509. Rectangular area lights:
- cast no shadows;
- are treated as a point light at their center by Blinn-Phong and shader materials;
- skip sheen, clearcoat and transmission in PBR's area path.

---

## 651: Subsurface scattering is only reachable through raw PBR uniforms

+++
status: open
priority: low
kind: enhancement
labels: area:materials, effort:m
created: 2026-11-23T12:29:09Z
+++

Follow-up to #538. Subsurface scattering:
- has no PBRSceneMaterial property; it is set through uniforms;
- has no texture for strength or color;
- has no Blinn-Phong version;
- has no glTF extension mapping.

---

## 652: Planar reflections miss content and have no clip plane

+++
status: open
priority: low
kind: enhancement
labels: area:renderer, effort:m
created: 2026-11-23T12:29:09Z
+++

Follow-up to #531. Planar reflections:
- have no clip plane, so meshes crossing the mirror show whole in the reflection;
- leave out shadows, transparent meshes and particles;
- draw one reflector per frame;
- are not drawn in stereo;
- are ignored on reflectors that are also transmissive (they share the transmission texture slot).

---

## 653: Decals are not archived

+++
status: open
priority: low
kind: enhancement
labels: area:renderer, effort:m
created: 2026-11-23T12:29:09Z
+++

Follow-up to #397. DecalMaterial holds an MTLTexture and is not saved in scene archives, and there is only one decal material type. Lit and normal-mapped decals wait on #510.

---

## 654: Shader materials lack stochastic transparency, weighted transparency and contact shadows

+++
status: open
priority: low
kind: enhancement
labels: area:materials, effort:m
created: 2026-11-23T12:29:09Z
+++

Follow-up to #539, #494 and #495. Shader materials:
- get alpha to coverage without the random offset for BlendMode.stochastic, unless their shader calls Lighting::stochasticAlpha;
- are always sorted, never drawn as weighted blended transparency;
- do not apply contact shadows.

---

## 655: Bloom and the HDR path are skipped in stereo and with multisampled view targets

+++
status: open
priority: low
kind: enhancement
labels: area:renderer, effort:m
created: 2026-11-23T12:29:09Z
+++

Follow-up to #640. The HDR path and bloom:
- do not run in stereo;
- do not run when the view's own target is multisampled;
- tone-map editor grids, decorations and node text along with the scene.

---

## 656: Keynote's Animation Blending slide does not show blending well

+++
status: closed
priority: low
kind: enhancement
labels: area:demo, effort:m
milestone: Demo
created: 2026-11-23T12:29:18Z
updated: 2026-12-08T19:22:08Z
closed: 2026-12-08T19:22:08Z
+++

The Animation Blending slide (KeynoteDemo.animationBlendingSlide) blends two hand-made clips on a box with a sphere head: a linear Bounce (body translation) and a Sway (body and head rotation). The blend between them is hard to read, and it does not look like character animation.

- `2026-12-08T19:22:08Z`: Moved to SceneSprocketsPresentation#2 with the demo app.

---

## 657: SceneView does not make its targets readable for decals, order-independent transparency or contact shadows

+++
status: closed
priority: medium
kind: bug
labels: area:ui, effort:s
created: 2026-11-23T12:31:06Z
updated: 2026-12-01T21:13:13Z
closed: 2026-12-01T21:13:13Z
+++

SceneView makes its drawable and depth readable (framebufferOnly false, depth shaderRead, not memoryless) only when it has shadows, fog, post-processing or auto exposure (needsPostPasses). Decals (#397), Environment.orderIndependentTransparency (#494) and Environment.contactShadows (#495) also need readable targets, so in a SceneView without those other features they are silently not drawn.

Steps:
1. Show a scene with a DecalMaterial box (and DecalRenderer) in SceneView, without sceneShadows, fog or post-processing.

Expected: the decal draws.
Actual: nothing is drawn; the same scene in an OffscreenRenderer with Shadows.requiredColorUsage draws the decal.

- `2026-12-01T21:13:13Z`: SceneView now keeps targets readable for DecalRenderer, orderIndependentTransparency and contactShadows. Not verified visually.

---

## 658: Subsurface scattering is barely visible

+++
status: open
priority: medium
kind: enhancement
labels: area:renderer, effort:l
milestone: Lighting-and-GI
created: 2026-11-23T13:31:43Z
updated: 2026-11-23T13:31:45Z
+++

The subsurface scattering added in #538 is hard to see. On the keynote's Subsurface slide (#646) the scattering head looks almost the same as the plain one: only a faint reddish tint near the shadow edge, even with the environment dimmed and strength at 1. Light does not bleed through thin parts (ears, nose), there is no softening of shading detail across the lit side, and backlit shapes do not glow.

The current model is a shader-only wrapped-diffuse term: it only adds tinted light past the terminator and does nothing for thickness, translucency or the blurring of lighting across the surface.

Related: #538 (current approximation), #651 (API gaps), #646 (demo slide).

## Proposed fix (per schwa)
Use proper subsurface scattering techniques instead of the wrapped-diffuse approximation.

---

## 659: SwiftUI views cannot be placed at positions in the scene graph

+++
status: open
priority: low
kind: feature
labels: area:ui, effort:l, research
created: 2026-11-23T13:31:54Z
updated: 2026-11-23T13:31:56Z
+++

There is no way to attach SwiftUI content to a point in 3D space: labels, buttons or inspectors that follow a node on screen. Apps have to project positions themselves and lay out an overlay by hand. Node text (SceneText) is drawn into the scene and is not interactive SwiftUI.

To consider: how a node refers to a SwiftUI view, how SceneView places the views over the scene each frame (and hides them when the node is hidden, culled or behind other geometry), and how this works with stereo and visionOS.

Related: #630 (keynote code samples as SwiftUI text instead of textured planes).

## Proposed fix (per schwa)
Some kind of proxy in the graph (a node feature marking where a view goes) and some kind of SwiftUI overlay on SceneView that positions the views at those proxies.

---

## 660: G-buffer normals and velocity are approximate and not available in SceneView

+++
status: open
priority: low
kind: enhancement
labels: area:renderer, effort:m
created: 2026-11-23T13:48:04Z
updated: 2026-11-23T13:48:09Z
+++

Follow-up to #510. The G-buffer pre-pass:
- ignores material normal maps and alpha cutouts (cutout holes show as solid);
- leaves out renderers that draw their own geometry (raymarched shapes, terrain, voxels, point clouds);
- gives skinned and morphed meshes the camera's motion only, not their deformation;
- is not drawn in stereo;
- has no SceneView modifier; only SceneGraphElement.gBuffer(_:) requests it.

---

## 661: Irradiance probes leave out shadows, transparency, skinned meshes and per-instance light

+++
status: open
priority: low
kind: enhancement
labels: area:renderer, effort:m, lighting
created: 2026-11-23T14:01:48Z
updated: 2026-11-23T14:01:52Z
+++

Follow-up to #532. Irradiance probe volumes:
- capture only the opaque scene and background: no shadows, transparent meshes, particles or decals;
- are captured only on request (ProbeVolume.capture), on the main thread, which is slow for many probes (six renders each);
- give skinned PBR meshes the environment's diffuse light (skinned instances carry no probe light);
- give Blinn-Phong's instanced copies the probe light at the first copy's origin;
- are not drawn in the editor (no gizmo for the volume or its probes);
- cover one volume at a time: the first volume containing a point wins, with no blending between volumes;
- are not used by shader materials.

---

## 662: MetalSprocketsAddOns has no built-in MetalFX spatial antialiasing/upscaling

+++
status: open
priority: low
kind: feature
labels: effort:m, area:renderer
created: 2026-11-23T14:16:15Z
updated: 2026-11-23T14:17:28Z
+++

MetalFX spatial antialiasing (built into MetalSprocketAddOns)

- `2026-11-23T14:17:28Z`: Related: #496 (TAA, could use MetalFX temporal), #559 (immersive has no AA).

---

## 663: Cryptic 'LTC' abbreviation in lighting shader names

+++
status: open
priority: low
kind: task
labels: area:renderer, effort:s
created: 2026-11-23T14:37:43Z
updated: 2026-12-01T21:02:20Z
+++

The area-light code uses the bare abbreviation 'LTC' (Linearly Transformed Cosines, Heitz et al. 2016) in file and symbol names, e.g. `MetalSprocketsLightingLTC.h`, `kLightingLTC1`, `kLightingLTC2`. Readers without graphics-research background can't tell what these are from the name alone.

\- `2026-11-23T14:38:27Z`: ## Proposed fix (per user)
Name it after the inventors (Heitz et al.) instead of the acronym, so readers know it's a specific published technique they can look up rather than having to guess what 'LTC' stands for.

---

## 664: Use hypbr materials in SceneSprockets

+++
status: open
priority: low
kind: feature
labels: area:materials, effort:l, deferred
created: 2026-11-23T14:42:16Z
updated: 2026-12-03T00:30:39Z
+++

SceneSprockets has no source of realistic, seamless PBR materials for demos and lighting tests.

hypbr (https://github.com/wrong-nebula/hypbr, MIT, cloned at ~/Projects/Vendor/hypbr) provides 500 tileable materials as glTF-style maps (albedo, OpenGL normal, ORM, height, plus anisotropy/curvature/etc.), with real-world tile sizes and projection hints in per-material JSON spec cards. Hosted maps are 512px WebP; higher resolutions come from its Python generator.

Caveat: project is ~2 days old and changing quickly.

- `2026-12-03T00:00:05Z`: Related: #694 (a keynote slide on PBR texture maps could use these materials).

---

## 665: SceneSprocketsMaterialX has its own MaterialX parser instead of using MetalSprocketsMaterialX

+++
status: closed
priority: high
kind: task
labels: area:materials, effort:m
created: 2026-11-23T17:40:29Z
updated: 2026-11-23T17:48:50Z
closed: 2026-11-23T17:48:50Z
+++

SceneSprocketsMaterialX (MaterialX.swift) parses .mtlx with its own XML parser (MaterialXElement) and resolves nodes without MaterialX's standard library. github.com/schwa/MetalSprocketsMaterialX has a full document model (xi:include, validation, filename and token resolution, bundled MaterialX 1.39.4 libraries). SceneSprockets does not depend on it.

Expected: SceneSprocketsMaterialX reads documents with MetalSprocketsMaterialX's MaterialX module. The current CPU conversion to PBRSceneMaterial stays as the fallback (decided in MetalSprocketsMaterialX #42). Existing tests and the keynote MaterialX spheres (#618) still pass.

Note: MetalSprocketsMaterialX has no release tag yet; other dependencies use .upToNextMinor(from:).

- `2026-11-23T17:48:50Z`: SceneSprocketsMaterialX now reads documents with MetalSprocketsMaterialX's MaterialX module (branch main, no tag yet); its own XML parser is gone. The CPU converter is unchanged. xi:include now works (test includedShadersAreFollowed).

---

## 666: PBR shaders have no hook for stitched MaterialX material functions

+++
status: closed
priority: high
kind: feature
labels: area:materials, effort:l
created: 2026-11-23T17:40:29Z
updated: 2026-11-23T18:00:31Z
closed: 2026-11-23T18:00:31Z
+++

The PBR fragment shader reads material values only from PBRMaterialUniforms and textures. There is no visible-function call site where a MetalSprocketsMaterialX stitched graph (which fills MXSurfaceInputs from an MXShadingContext) can supply the material inputs at a surface point, so stitched graphs cannot drive the PBR renderer.

Expected: a PBR material can optionally evaluate its inputs through a linked stitched function. Materials without one pay no cost (decided in MetalSprocketsMaterialX #35: function-constant gated). Lights and environment stay with MetalSprocketsLighting (MetalSprocketsMaterialX #37).

- `2026-11-23T18:00:31Z`: PBR shaders call an optional MaterialX surface function (#666). PBRMaterial.surfaceFunction (VisibleFunction + parameter buffer + MXTexture table + textures). PBRModel collects them once; when any exist, PBRRenderer draws with fragment_main_surface / fragment_weighted_surface, which call the material's entry of a visible function table; other models use the unchanged shaders. Surface inputs start from the material's factors and replace factors and textures for base color/opacity, normal, metallic, roughness, specular, specular color, IOR, transmission, sheen, clearcoat (+ normal), iridescence, occlusion and emissive. Limits: object space = world space, time/frame = 0, the occlusion and emissive debug views still read the uniforms. MetalSprocketsPBRShaders now depends on the MaterialXMetalShaders product (added upstream). Test: SurfaceFunctionTests.

---

## 667: MaterialX documents do not render through stitched node graphs

+++
status: closed
priority: medium
kind: feature
labels: area:materials, effort:m
depends: 665, 666
created: 2026-11-23T17:40:35Z
updated: 2026-11-23T18:06:28Z
closed: 2026-11-23T18:06:28Z
+++

Even with the parser and PBR hook in place, SceneSprocketsMaterialX still converts every material on the CPU. Materials whose surface shader inputs are driven by per-pixel node graphs (#620) need to be stitched with MetalSprocketsMaterialX's GraphStitcher/SurfaceMapping and rendered through the PBR hook, with the CPU converter used only when stitching fails.

Expected: the #620 cases (noise, texcoord transforms, math on images, images on inputs without a PBR texture slot) render, and warnings report only what neither path handles.

- `2026-11-23T18:06:28Z`: SceneSprocketsMaterialX compiles materials the CPU conversion cannot handle into PBR surface functions (MetalSprocketsMaterialX GraphStitcher.stitchSurface) and keeps the CPU result otherwise. Shaders without a CPU path (any with a MetalSprocketsMaterialX SurfaceMapping, e.g. realitykit_pbr_surfaceshader) are stitched too. Image nodes load their files (linear; the graph converts colorspaces). Warnings now only report what neither path handles. Tests: texcoordGraphRendersPerPixel (renders a u ramp), usdPreviewSurfaceAndUnsupportedInputs (noise2d now stitched).

---

## 668: Particles always run in reverse-Z, so they test depth wrongly in a normal-Z view

+++
status: blocked
priority: medium
kind: bug
labels: effort:s, area:renderer
depends: 325
created: 2026-11-24T17:45:09Z
updated: 2026-12-01T21:13:23Z
+++

Particles.swift:107 sets runtime.reverseZ = true for every view. Since #325 a view can use normal Z, but the particle runtime is not told. In a normal-Z view, particle depth tests, depth clears and scene-depth collision run the wrong way.

Repro:
1. Make a view that uses normal Z.
2. Add a particle system behind and in front of scene geometry.

Expected: particles occlude and are occluded correctly.
Actual: depth tests are inverted.

MetalSprocketsParticles already supports both directions via ParticleSystemRuntime.reverseZ (MetalSprocketsParticles#144, #246).

- `2026-12-01T21:13:23Z`: Blocked: #325 (normal-Z views) is not done; all views are reverse-Z today, so particles are currently correct.

---

## 669: Keynote demo on macOS cannot show source code and description at the same time

+++
status: closed
priority: medium
kind: enhancement
labels: area:demo, effort:s
created: 2026-11-26T19:58:15Z
updated: 2026-12-01T21:46:05Z
closed: 2026-12-01T21:46:05Z
+++

On macOS there is room to show a slide's source code and its description together, but the keynote demo shows only one at a time.

- `2026-12-01T21:36:53Z`: On macOS the keynote code card now shows the summary above the code; other platforms keep tap-to-swap. Needs a visual check.
- `2026-12-01T21:46:05Z`: Summary shows centered above the code on macOS; verified by user.

---

## 670: MaterialX marble sphere pattern shifts as the sphere moves

+++
status: closed
priority: medium
kind: bug
labels: area:materials, effort:s
created: 2026-11-26T19:58:15Z
updated: 2026-12-01T21:03:06Z
closed: 2026-12-01T21:03:06Z
+++

In the keynote demo's MaterialX slide, the marble (standard_surface_marble_solid) sphere's pattern animates while the slide slides in and out, and as the sphere spins. The pattern should stay fixed to the sphere's surface.

MaterialX's <position> node defaults to object space, but the PBR shading context sets positionObject to the world-space position (PBRLighting.h surfaceContext), so the noise is sampled at different points as the sphere moves.

- `2026-12-01T21:03:06Z`: Fixed in lnnxyprl (PBR: give MaterialX an object-space position).

---

## 671: Bloom slide: light bleed onto the cubes is hard to see

+++
status: closed
priority: medium
kind: bug
labels: area:demo, effort:s
created: 2026-11-26T20:02:02Z
updated: 2026-12-01T21:17:50Z
closed: 2026-12-01T21:17:50Z
+++

On the keynote demo's Bloom slide, the bloom from the glowing shapes barely shows bleeding onto the cubes.

- `2026-12-01T21:17:50Z`: Replaced the distant cubes with dim pillars beside the rings so the glow spills onto them.

---

## 672: Stochastic slide title doesn't say what it shows

+++
status: closed
priority: low
kind: enhancement
labels: area:demo, effort:xs
created: 2026-11-26T20:02:02Z
updated: 2026-12-01T21:11:12Z
closed: 2026-12-01T21:11:12Z
+++

The keynote demo's slide titled "Stochastic" demonstrates stochastic transparency, but the title alone doesn't say so. Suggested title (per user): "Stochastic Transparency".

- `2026-12-01T21:11:12Z`: Renamed slide to 'Stochastic Transparency'.

---

## 673: Investigate Metal-PathTracer-arm64 as a path tracing reference

+++
status: open
priority: low
kind: task
labels: research, area:renderer, effort:m, deferred
created: 2026-11-30T18:04:44Z
updated: 2026-12-03T00:30:39Z
+++

Investigate https://github.com/dariopagliaricci/Metal-PathTracer-arm64 (MIT) as a reference for path tracing in SceneSprockets.

It is a standalone C++/ObjC++/Metal research renderer, not a library. Areas of interest: HWRT setup + software BVH fallback, env-map importance sampling/MIS, BSDFs (lambert, metal, dielectric, glTF PBR), MikkTSpace tangents, OIDN denoise, megakernel vs wavefront execution. Bundled assets have separate (often CC BY-NC-SA) licences.

---

## 674: Investigate render graph techniques from 'Practical Efficient Rendergraphs'

+++
status: open
priority: low
kind: task
labels: research, area:renderer, effort:m, deferred
created: 2026-11-30T18:09:26Z
updated: 2026-12-03T00:30:39Z
+++

Source: https://ipotrick.github.io/site/blogs/practical-efficient-rendergraphs/

The renderer's pass scheduling and transient resource handling have not been compared against the techniques in this post. Investigate which apply to SceneSprockets / MetalSprockets (Metal 4: explicit barriers, residency, heaps).

Techniques of interest:
- Per-resource access timelines with implicit dependencies (write after previous access, read after last write)
- Merging consecutive reads (and 'write concurrent' accesses) into access groups to drop redundant barriers
- Batching independent passes and issuing one merged barrier per batch
- Reordering passes to the earliest batch after their latest dependency (critical-path batch count)
- Transient memory aliasing via lifetime-sorted rectangle packing in heaps (author saw ~50% transient memory saved)
- 'Wiggling' non-critical passes later to shrink overlapping lifetimes
- Grouping passes by kind (blit/compute/render) within a batch to cut encoder switches
- Static/precompiled graphs with per-frame patching of dynamic resources (e.g. drawable)
- Whole-resource state tracking; skip tracking static assets

Outcome: a short write-up of which techniques fit, expected benefit, and follow-up issues.

---

## 675: Support lens field curvature in depth of field

+++
status: open
priority: low
kind: feature
labels: area:renderer, effort:m, subtask, deferred
milestone: Rendering-2
created: 2026-11-30T21:07:02Z
updated: 2026-12-03T00:30:39Z
+++

Part of #45. Depends on #641.

Let a perspective camera opt into a curved surface of best focus. With some real lenses, a flat wall parallel to the sensor can be sharp in the center and soft at the edges.

Start with one radial curvature parameter on the camera. Use it to vary the focus depth across the image when computing the circle of confusion in the depth-of-field pass. Zero curvature gives the same result as #641. A demo with a flat grid and a focus sweep should make it easy to see the center and edges come into focus at different distances.

If we need to match a specific lens later, explore a sampled 2D focus surface and a measured vignetting profile. Start with manually authored settings and leave RAW calibration for a follow-up.

Reference: [Real Cameras are Radiometric](https://arxiv.org/html/2611.25265v2)

---

## 676: Breaking MetalSprockets bumps need manual, ordered releases across many repos and break CI

+++
status: open
priority: medium
kind: task
labels: area:build, effort:m, deferred
created: 2026-11-30T22:41:35Z
updated: 2026-12-03T00:30:39Z
+++

A breaking MetalSprockets release (0.3.x to 0.4.x) has to be carried by hand through every package in the graph, in dependency order. Each step is easy to get wrong, and mistakes only show up in CI after a tag is pushed.

What happened with the MetalSprockets 0.4.1 bump:

1. MetalSprocketsParticles, MetalSprocketsAddOns and MetalSprocketsMaterialX each pin MetalSprockets with `.upToNextMinor`, so each needed a Package.swift edit, a commit and a new tag before SceneSprockets could resolve.
2. Example and demo support packages inside those repos have their own MetalSprockets pins, which were missed at first.
3. SceneSprockets examples depend on SceneSprocketsAddOns (on `main`), and SceneSprocketsAddOns depends back on SceneSprockets (on `main`) and on MetalSprocketsAddOns. So SceneSprockets had to be tagged before SceneSprocketsAddOns could be updated, and SceneSprockets demos could not resolve until after that.
4. Committed Package.resolved files (root, example support packages, xcodeproj workspaces) and Xcode DerivedData SourcePackages caches keep old `main` revisions. Resolution failed locally until these were deleted.
5. SceneSprockets 0.2.0 was tagged while the demo Package.resolved still pinned the old SceneSprocketsAddOns. The Xcode CI job failed on the tag with:

```
Failed to resolve dependencies Dependencies could not be resolved because 'scenesprockets' depends on 'metalsprocketsaddons' 0.4.0..<0.5.0 and 'scenesprocketsaddons' depends on 'metalsprocketsaddons' 0.3.0..<0.4.0.
```

A follow-up 0.2.1 was needed only to fix the demo lockfile.

There is no single list of which repos and which nested Package.swift / Package.resolved files pin MetalSprockets, and no check before tagging that all of them resolve together.

---

## 677: Keynote demo background is flat black

+++
status: closed
priority: low
kind: enhancement
labels: area:demo, effort:xs
created: 2026-12-01T21:47:54Z
updated: 2026-12-02T17:19:28Z
closed: 2026-12-02T17:19:28Z
+++

The keynote demo draws every slide over a pure black background, which looks flat.

## Proposed fix (per schwa)
Use a slight gradient instead of pure black.

- `2026-12-02T17:19:28Z`: Keynote clears to transparent and draws a SwiftUI LinearGradient behind the scene.

---

## 678: Keynote has no slide on category masks

+++
status: closed
priority: low
kind: enhancement
labels: area:demo, effort:s
created: 2026-12-02T17:28:45Z
updated: 2026-12-02T17:44:55Z
closed: 2026-12-02T17:44:55Z
+++

The SceneKit Features demo shows node category masks (which cameras draw a node, which lights light it). The keynote uses category masks internally to keep each slide's lights on that slide, but no slide presents the feature.

- `2026-12-02T17:44:55Z`: Added a Category Masks slide: a red light that lights only group B, and a toggle that hides group B from the camera.

---

## 679: Keynote Shadows slide shows only directional shadows

+++
status: closed
priority: low
kind: enhancement
labels: area:demo, effort:s
created: 2026-12-02T17:28:45Z
updated: 2026-12-02T17:50:05Z
closed: 2026-12-02T17:50:05Z
+++

The Shadows demo shows directional, spot and point light shadows, shadow intensity, softness and color, and a floor that can stop receiving shadows. The keynote's Shadows slide has only a directional sun (Cast Shadows, Sun Angle, Shadow Spin), and Shadow Settings covers cascades and resolution.

- `2026-12-02T17:50:05Z`: Shadows slide: Shadow Light (directional/spot/point), intensity, softness, blue shadows and Floor Receives Shadows.

---

## 680: Keynote shows only metaballs from the signed distance field features

+++
status: closed
priority: low
kind: enhancement
labels: area:demo, effort:s
created: 2026-12-02T17:28:45Z
updated: 2026-12-02T17:55:09Z
closed: 2026-12-02T17:55:09Z
+++

The Signed Distance Fields demo shows merging metaballs, a carved box, a lens and a capsule chain. The keynote's Metaballs slide shows only the metaballs.

- `2026-12-02T17:55:09Z`: Renamed the Metaballs slide to Signed Distance Fields and added an SDF Shape choice: Metaballs, Carved, Lens, Chain.

---

## 681: Keynote does not show the dice styles or roll on demand

+++
status: closed
priority: low
kind: enhancement
labels: area:demo, effort:s
created: 2026-12-02T17:28:45Z
updated: 2026-12-02T18:07:16Z
closed: 2026-12-02T18:07:16Z
+++

The Dice demo shows D4 to D20 dice in a dozen PBR styles and rolls on click or Space. The keynote's Physics slide throws dice in mixed styles on a timer (Auto-roll), but does not present the styles or let the presenter roll.

- `2026-12-02T18:07:16Z`: Physics slide: Dice Style choice (Mixed or one PBR style); Roll Dice already rolls on demand. Checked by render; no golden because the dice physics is not deterministic.

---

## 682: Keynote deck does not cover everything the standalone demos show

+++
status: closed
priority: low
kind: task
labels: area:demo, effort:m, has-subtasks
depends: 678, 679, 680, 681
created: 2026-12-02T17:28:45Z
updated: 2026-12-02T17:29:18Z
closed: 2026-12-02T17:29:18Z
+++

Goal: the keynote deck shows every feature the standalone demos (SceneKit Features, Shadows, Many Lights, Signed Distance Fields, Dice) show, so it can be the main demo. The Gears demo is out of scope.

- `2026-12-02T17:29:18Z`: Duplicate of #443; its subtasks moved there.

---

## 683: Keynote Video Textures slide uses a weak video

+++
status: closed
priority: low
kind: enhancement
labels: area:demo, effort:s
created: 2026-12-02T20:54:45Z
updated: 2026-12-08T19:22:08Z
closed: 2026-12-08T19:22:08Z
+++

The keynote's Video Textures slide plays AppleEventVideo.mp4 (DemoAssets). The video does not show off video textures well.

## Proposed fix (per schwa)
Use a better video.

- `2026-12-03T03:58:47Z`: Replaced with a 10 s Big Buck Bunny clip (640x360, 258 KB, CC BY 3.0, credited in CREDITS.md); screen is now 16:9. Offscreen renders show the screen black (no video frames headless), so needs a check in the app.
- `2026-12-08T19:22:08Z`: Moved to SceneSprocketsPresentation#3 with the demo app.

---

## 684: Keynote Gizmos slide's ceiling circle shows on neighbouring slides during transitions

+++
status: closed
priority: low
kind: bug
labels: area:demo, effort:s
created: 2026-12-02T20:54:45Z
updated: 2026-12-02T21:04:05Z
closed: 2026-12-02T21:04:05Z
+++

The keynote's Gizmos slide has a circle on its "ceiling". While the camera flies to or from that slide, the circle is visible over the neighbouring slides.

Steps:
1. Run the keynote and go to the slide before Gizmos.
2. Advance to Gizmos (or advance from Gizmos to the next slide).

Expected: the circle is not seen over other slides.
Actual: it is visible during the transition.

## Proposed fix (per schwa)
Do not show the circle until the transition into the slide has finished, and hide it as the transition out starts.

- `2026-12-02T21:04:05Z`: Editor gizmos (which draw every light's icon) now turn off as the camera leaves the Gizmos slide and on only after it arrives. Test gizmosSlideEditorGizmosWaitForTheTransition fails before (leaving case) and passes after. Assumes the circle was a light icon from the editor gizmos; not checked on screen.

---

## 685: Keynote slide descriptions leave out concrete details

+++
status: closed
priority: low
kind: enhancement
labels: area:demo, effort:s
created: 2026-12-02T20:55:49Z
updated: 2026-12-02T21:12:36Z
closed: 2026-12-02T21:12:36Z
+++

The one-sentence slide descriptions (KeynoteSummaries) are generic. They leave out details that make a slide's point, for example how many lights the Many Lights slide is drawing.

- `2026-12-02T20:56:26Z`: Related: #687 (plain-English rewrite of the same descriptions).
- `2026-12-02T21:12:36Z`: Slide descriptions rewritten with concrete details from each slide; Many Lights and Instancing give live counts from their controls.

---

## 686: Keynote Performance slide is named for the wrong thing and shows its stats as an in-scene subtitle

+++
status: closed
priority: low
kind: enhancement
labels: area:demo, effort:s
created: 2026-12-02T20:55:49Z
updated: 2026-12-02T21:09:26Z
closed: 2026-12-02T21:09:26Z
+++

The keynote's Performance slide shows instancing ("464 crates, 3 draw calls"), but its title is "Performance". The crate and draw-call counts are drawn as a subtitle in the scene instead of in the slide's description.

## Proposed fix (per schwa)
Rename the slide to "Instancing", remove the in-scene subtitle, and put its information in the slide's description.

- `2026-12-02T21:09:26Z`: Renamed to Instancing, removed the in-scene crate count, and the slide description now gives the count and how they draw.

---

## 687: Keynote slide descriptions use AI-sounding phrasing

+++
status: closed
priority: low
kind: enhancement
labels: area:demo, effort:s
created: 2026-12-02T20:56:24Z
updated: 2026-12-02T21:15:38Z
closed: 2026-12-02T21:15:38Z
+++

Some slide descriptions read like AI-generated marketing copy, for example "a single modifier" / "with one view modifier" in KeynoteSummaries. The descriptions (KeynoteSummaries) and speaker notes should be plain, direct technical English.

## Proposed fix (per schwa)
Rewrite all slide descriptions with the simple-english skill (ASD-STE100 Simplified Technical English).

- `2026-12-02T20:56:26Z`: Related: #685 (more concrete details in the same descriptions).
- `2026-12-02T21:15:38Z`: Slide descriptions rewritten in simple English (with #685); speaker notes cleaned of filler ('for free', 'one more argument', 'a single modifier'-style phrasing) and semicolons.

---

## 688: Keynote Signed Distance Fields slide shows few shape types

+++
status: closed
priority: low
kind: enhancement
labels: area:demo, effort:m
created: 2026-12-02T20:56:42Z
updated: 2026-12-02T21:21:15Z
closed: 2026-12-02T21:21:15Z
+++

The Signed Distance Fields slide shows spheres (metaballs), a rounded box with a sphere cut out, a two-sphere lens and a capsule chain. It does not show the range of shapes and operations signed distance fields can make, so the slide looks plain.

## Proposed fix (per schwa)
Show more shape types on the slide.

- `2026-12-02T21:21:15Z`: Added Drilled Cube (CSG) and Molecule shapes, and the slide now cycles through all six shapes by default. New primitive types (torus, cylinder, etc.) would need SceneSprocketsAddOns changes; the add-on has only sphere, rounded box and capsule.

---

## 689: Keynote lighting changes a lot from slide to slide

+++
status: closed
priority: low
kind: enhancement
labels: area:demo, effort:m
created: 2026-12-02T20:57:26Z
updated: 2026-12-02T21:27:07Z
closed: 2026-12-02T21:27:07Z
+++

Each keynote slide sets up its own lights, so brightness, color and direction change noticeably as the deck moves between slides, including between slides that do not need different lighting. The deck looks less consistent than it should.

Some slides need their own lighting (for example Lights, Many Lights, Shadows, Fog, Bloom, Subsurface).

## Proposed fix (per schwa)
Unify the lighting across slides as much as possible, and keep slide-specific lighting only where the slide's subject needs it.

- `2026-12-02T21:27:07Z`: 23 slides now share addStandardLighting (white key + cool fill). Slides about lighting keep their own: Scene Graph, Lights, Category Masks, Many Lights, Shadows, Shadow Settings, Fog, Bloom, Subsurface, Mirrors, Stochastic Transparency, Decals, Terrain, Voxels, Toon, SDF, Particles, Mesh Emitters, PBR Extensions, glTF, Instancing, Thank You.

---

## 690: Faded ShaderMaterial meshes show their back faces

+++
status: closed
priority: medium
kind: bug
labels: area:materials, effort:s
created: 2026-12-02T21:35:02Z
updated: 2026-12-02T23:34:10Z
closed: 2026-12-02T23:34:10Z
+++

When a node with a ShaderMaterial fades (node opacity below 1 on an otherwise opaque material), its back faces and far side blend through the front. Blinn-Phong does not do this (#327: depth-only pass, then color only on the nearest surface); ShaderMaterial draws once with no depth write.

Seen on the keynote's Custom Shaders slide during the slide transition: the far side of the torus shows through, and the pink capsule shows a seam line at its edge. At opacity 0.5 offscreen it is clear; Blinn-Phong shapes at the same opacity look correct.

Expected: a faded closed ShaderMaterial mesh blends as one surface, like a faded quad.
Actual: back faces blend in index order over the front faces.

- `2026-12-02T23:34:10Z`: ShaderMaterial now draws faded meshes like Blinn-Phong: depth-only pass, then color on the nearest surface. Test fadedClosedShaderMaterialMeshBlendsOnce fails before (box 164 vs quad 187) and passes after; the Custom Shaders slide at opacity 0.5 renders cleanly.

---

## 691: Golden images of transparent renders are compared without a background

+++
status: closed
priority: low
kind: task
labels: area:build, effort:s
created: 2026-12-02T21:36:44Z
updated: 2026-12-08T19:22:08Z
closed: 2026-12-08T19:22:08Z
+++

The keynote goldens now have a transparent background (#677), because the keynote clears to alpha 0 and draws its gradient in SwiftUI. The golden PNGs store that transparency, so they are hard to review (viewers show white or a checkerboard) and the comparison ignores how the image looks over a background. The package uses GoldenImage 0.1.7.

## Proposed fix (per schwa)
Update GoldenImage to 0.1.9 or newer, and use its background support for golden images of renders with a transparent background.

- `2026-12-03T03:05:05Z`: Tried 2026-12-02. GoldenImage 0.1.9 (with or without a background) fails the keynote goldens that have semi-transparent pixels (light icon lines, particle haze): keynote-category-masks, keynote-shadow-settings, keynote-shadows-spot, keynote-particles. It fails even against a golden freshly recorded from the same render, which ImageMagick reports as identical (PSNR 120). With .roundTripToDisk every golden fails, opaque ones too. So 0.1.9 composites an in-memory CGImage (premultipliedFirst, from DemoSnapshot.image) differently from the same image loaded from PNG. Reverted; the packages stay on 0.1.7.
- `2026-12-03T03:05:05Z`: Question 1 (decision): GoldenImage 0.1.9 compares semi-transparent pixels differently for in-memory and PNG-loaded images; should this wait for a GoldenImage fix? Recommended: Yes: file the bug in GoldenImage, fix it there, then retry this with the fixed version
- `2026-12-03T03:53:28Z`: Filed upstream as GoldenImage#42. Waiting on that fix.
- `2026-12-03T03:53:30Z`: Answer 1: Yes (schwa, 2026-12-02): filed as GoldenImage#42.
- `2026-12-08T19:22:08Z`: Moved to SceneSprocketsPresentation#4 with the demo app.

---

## 692: Keynote Scene Graph slide's planets are plain colored spheres

+++
status: closed
priority: low
kind: enhancement
labels: area:demo, effort:s
created: 2026-12-02T23:42:24Z
updated: 2026-12-03T02:25:22Z
closed: 2026-12-03T02:25:22Z
+++

The Scene Graph slide's sun, planets and moon use flat Blinn-Phong colors, so the solar system looks plain.

## Proposed fix (per schwa)
Use textures for the planets.

- `2026-12-03T02:25:22Z`: Planets and moon use generated textures (PlanetTextures: rocky, oceanic, banded, moon) from noise on the sphere, cached once per kind.

---

## 693: Keynote MaterialX slide has no animated material

+++
status: closed
priority: low
kind: enhancement
labels: area:demo, area:materials, effort:m
depends: 700
created: 2026-12-02T23:49:30Z
updated: 2026-12-03T18:35:21Z
closed: 2026-12-03T18:35:21Z
+++

The MaterialX slide shows static materials (gold, car paint, jade, and node-graph examples like brick, marble and brass). Nothing shows that a MaterialX node graph's inputs can change at run time.

## Proposed fix (per schwa)
Show a node-graph MaterialX material with an animated parameter, for example a blend between two materials.

- `2026-12-03T17:34:35Z`: Investigated 2026-12-02. Feasible: stitched MaterialX graphs read their values from a float4 parameters buffer at run time, and MetalSprocketsMaterialX's StitchedGraph already maps parameter names to slots with a setter. SceneSprocketsMaterialX drops that map after building the buffer (shared storage, bound directly by the PBR renderer). Needed: keep the map and add a setter on MaterialXDocument.Material, a way to keep chosen inputs out of constant folding, and per-frame safety for in-flight frames; filed as #700. For the slide: a .mtlx that mixes two materials (e.g. marble and brick) by a float input, animated by the keynote. Not checked: whether the stitcher supports mixing two surface shaders; if not, mix colors and roughness inside one standard_surface.
- `2026-12-03T18:35:21Z`: The MaterialX slide animates the marble example's vein color (base_color_2) and sharpness (noise_power), its nodegraph interface inputs, through MaterialXDocument.Material.parameters (#700). Animate Marble toggles it.

---

## 694: Keynote has no slide on PBR texture maps

+++
status: closed
priority: low
kind: enhancement
labels: area:demo, effort:m
created: 2026-12-03T00:00:05Z
updated: 2026-12-03T02:34:43Z
closed: 2026-12-03T02:34:43Z
+++

The keynote never shows which texture maps a PBR material can use. PBRMaterial has texture slots for base color, metallic-roughness, normal, occlusion and emissive, plus glTF extension maps (transmission, thickness, specular, specular color, iridescence, iridescence thickness, anisotropy, sheen color, sheen roughness, clear coat, clear coat roughness, clear coat normal, diffuse transmission). The Materials slide shows flat-colored PBR materials, and the dice tray is the only textured PBR material in the deck.

## Proposed fix (per schwa)
Add a new slide that shows the various texture maps PBR materials can use.

Related: #664 (hypbr materials) could supply the textures.

- `2026-12-03T02:34:43Z`: New PBR Texture Maps slide: one wood material with color, then normal, metallic-roughness and emissive maps added tile by tile. Notes mention occlusion and the glTF extension maps.

---

## 695: Keynote Paths slide calls its markers cars

+++
status: closed
priority: low
kind: enhancement
labels: area:demo, effort:xs
created: 2026-12-03T00:00:14Z
updated: 2026-12-03T00:39:42Z
closed: 2026-12-03T00:39:42Z
+++

On the Paths slide, the objects that follow the track are a box with a cone on the front. They do not look like cars, but the slide calls them cars everywhere the viewer sees it: the caption ("The cars stay on the track as it turns."), the speaker notes, the code sample (`car.constraints = ...`) and the "Car Speed" control.

## Proposed fix (per schwa)
Do not call them cars.

- `2026-12-03T00:39:42Z`: Renamed to arrows in the caption, speaker notes, code sample, Arrow Speed control and node labels.

---

## 696: Editor gizmos cannot show skeletons

+++
status: closed
priority: low
kind: feature
labels: area:ui, effort:m
created: 2026-12-03T00:00:20Z
updated: 2026-12-03T02:42:35Z
closed: 2026-12-03T02:42:35Z
+++

EditorGizmos draws the grid, axes, light and camera icons, bounds and paths, but nothing for skinned meshes. There is no way to see a skeleton's joints and bones, for example the tube's skeleton on the keynote's Deformation slide or the fox on the Mesh Emitters slide.

## Proposed fix (per schwa)
Render skeleton gizmos.

- `2026-12-03T02:42:35Z`: EditorGizmos.Options.skeletons (in .all): bones from each joint to its parent joint and a mark per joint, colored by Style.skeletonColor. The keynote's Deformation and Mesh Emitters slides show them.

---

## 697: Editor gizmo sizes and colors are fixed

+++
status: closed
priority: low
kind: enhancement
labels: area:ui, effort:s
created: 2026-12-03T00:12:31Z
updated: 2026-12-03T01:15:58Z
closed: 2026-12-03T01:15:58Z
+++

EditorGizmos.iconSize (48 points), gridExtent (10) and gridSpacing (1) are static constants, and so are its colors (gridColor, iconColor, selectedColor, pathColor; the axes are hard-coded red, green and blue). Callers cannot change how big light and camera icons are, how large and fine the grid is, or what color anything is drawn in. Light icons cannot take the color of their light, for example (useful on the keynote's Category Masks slide, where a white and a red light look the same). On the keynote's light slides, the spot light's cone icon is also large compared with the slide. TransformGizmo already has a settable size (default 110 points).

- `2026-12-03T00:21:16Z`: The Shadows slide now has two spot-capable lights; their cone icons cover much of the slide (see golden keynote-shadows-spot). Left as is for now, pending icon size control.
- `2026-12-03T00:22:06Z`: Related: #698 (spot icon out of scale with the other light icons).
- `2026-12-03T01:15:58Z`: EditorGizmos.Style: icon size, grid extent and spacing, grid/axis/icon/selected/path colors, and tintsLightIcons. shapes, element and hitTest take a style; the default draws as before. The demo exposes DemoScene.editorGizmoStyle; keynote light slides tint light icons by light color.

---

## 698: Spot light gizmo icon is much larger than other light icons

+++
status: closed
priority: low
kind: bug
labels: area:ui, effort:xs
created: 2026-12-03T00:22:06Z
updated: 2026-12-03T00:36:53Z
closed: 2026-12-03T00:36:53Z
+++

In EditorGizmos.lightLines, a spot light's cone icon is 2 × iconSize long (about 96 points on screen, shorter only when the light's range is smaller), while a point light's icon has a radius of 0.25 × iconSize (about 12 points) and a directional light's arrow is 1 × iconSize (about 48 points). A spot icon is about eight times the size of a point light icon. On the keynote's Shadows slide (golden keynote-shadows-spot) the two spot cones cover much of the slide.

## Proposed fix
Shorten the spot cone to about 0.5 × iconSize so it matches the other icons.

Related: #697 (configurable gizmo sizes).

- `2026-12-03T00:36:53Z`: Spot cone icon is now 0.5 × iconSize long, like the other light icons.

---

## 699: SceneSprocketsDemoSupport test run sometimes takes 15+ minutes instead of ~2

+++
status: closed
priority: medium
kind: bug
labels: area:build, effort:m
created: 2026-12-03T02:25:23Z
updated: 2026-12-08T19:22:08Z
closed: 2026-12-08T19:22:08Z
+++

Running the SceneSprocketsDemoSupport tests (xcb test) usually takes about 140 s of test time. Three of the last six runs on 2026-12-02 ran past 15 minutes and were killed; rerunning the same code then passed in about 140 s.

A sample of the stuck swiftpm-testing-helper (one thread at ~95% CPU after 16 minutes) showed the main thread in GoldenImageTests.matchesGolden → DemoSnapshot.render → KeynoteDemo.init, building slides (voxelsSlide → VoxelGrid.magicaVoxelModels, terrainSlide → Terrain.init). It was moving through slide building, not stuck at one call. About 40 coremedia videomediaconverter/videomentor threads were also alive.

Not known yet: which test is slow, and whether the machine load (load average ~7 at the time) or the video texture slide's AVPlayer threads are involved.

- `2026-12-08T19:22:08Z`: Moved to SceneSprocketsPresentation#5 with the demo app.

---

## 700: MaterialX materials cannot change input values after loading

+++
status: closed
priority: low
kind: feature
labels: area:materials, effort:m
created: 2026-12-03T17:34:35Z
updated: 2026-12-03T18:26:13Z
closed: 2026-12-03T18:26:13Z
+++

A MaterialXDocument material's inputs are fixed once it is loaded, so an app cannot animate or edit them (for example a mix amount, a color, or a noise scale).

MaterialX itself has parameters: a nodegraph publishes interface inputs and nodes bind to them with interfacename. MetalSprocketsMaterialX handles them: each interface input (and every literal node input) becomes a named parameter slot in the stitched graph (GraphStitcher.swift, resolve with interfaceName), StitchedGraph.parameters maps names to slots, and StitchedGraph.set writes values. Color-space conversion is a graph node after the read, so values set at run time are still converted. Constant folding (GraphStitcher.foldConstants) is off by default and SceneSprocketsMaterialX does not turn it on.

What is missing, in SceneSprocketsMaterialX:
- SurfaceStitcher.material(shader:replacing:) copies parameterData into an MTLBuffer (shared storage, bound directly by the PBR renderer) and drops the name-to-slot map, so nothing outside can find an input's slot.
- Only materials compiled to a surface function have a graph. Materials without per-pixel nodes are converted on the CPU into PBR uniforms (math on constants worked out at load), so they have no graph parameters.
- Writing the shared buffer while earlier frames are in flight can apply a value a frame early or late.

Found while investigating #693.

- `2026-12-03T18:26:13Z`: MaterialXDocument.Material.parameters (MaterialXDocument.Parameters): names and set(_:to:) for a compiled material's inputs, written into its parameters buffer. compilesEveryMaterial: true compiles materials the CPU could convert, so they get parameters too. Values set while frames are in flight can apply a frame early or late (documented).

---

## Milestone M1: Correctness

+++
status: closed
created: 2026-11-16T20:12:42Z
updated: 2026-11-20T06:32:00Z
closed: 2026-11-17T18:32:37Z
+++

Bugs and wrong behavior.

---

## Milestone M2: Performance

+++
status: closed
created: 2026-11-16T20:12:42Z
updated: 2026-11-20T06:32:07Z
closed: 2026-11-20T05:53:00Z
+++

Speed and memory.

---

## Milestone M3: Features

+++
status: closed
created: 2026-11-16T20:12:42Z
updated: 2026-11-20T06:32:17Z
closed: 2026-11-17T18:07:09Z
+++

New capabilities and missing API.

---

## Milestone M4: Nice-to-have

+++
status: closed
created: 2026-11-16T20:12:42Z
updated: 2026-11-23T02:14:13Z
closed: 2026-11-23T02:14:13Z
+++

Out of sequence. Large or speculative work.

---

## Milestone M5: VisionOS

+++
status: closed
created: 2026-11-17T17:28:41Z
updated: 2026-11-23T02:14:51Z
closed: 2026-11-23T02:14:51Z
+++

---

## Milestone M6: Big-World

+++
status: open
created: 2026-11-17T18:01:46Z
updated: 2026-11-23T02:14:51Z
+++

Scale and performance: very large worlds, precision, bounds hierarchy, instancing cost, large-scene speed.

---

## Milestone M7: Rendering

+++
status: open
created: 2026-11-17T18:07:08Z
updated: 2026-11-20T06:32:25Z
+++

Renderer gaps and fixes: lights, shadows, MSAA, exposure, depth, debug overlays and renderer structure.

---

## Milestone M8: Physics-and-Scene

+++
status: open
created: 2026-11-17T18:07:08Z
updated: 2026-11-20T06:32:46Z
+++

Physics, scene graph, assets and UI features.

---

## Milestone M9: PBR-Merged-Geometry

+++
status: closed
created: 2026-11-19T03:27:31Z
updated: 2026-11-20T06:32:53Z
closed: 2026-11-20T00:34:57Z
+++

Decide whether PBR keeps the merged-geometry path (#545), and fix the issues it causes or blocks.

---

## Milestone M10: Performance-2

+++
status: closed
created: 2026-11-20T06:00:25Z
updated: 2026-11-23T02:14:51Z
closed: 2026-11-23T02:14:51Z
+++

Frame time, CPU cost and scaling to large scenes, with benchmarks to measure them.

---

## Milestone M11: Reliability

+++
status: closed
created: 2026-11-20T06:00:25Z
updated: 2026-11-23T02:14:51Z
closed: 2026-11-23T02:14:51Z
+++

Crashes, races and flaky tests: malformed input, threading and CI stability.

---

## Milestone M12: Rendering-2

+++
status: open
created: 2026-11-20T06:01:40Z
updated: 2026-11-23T02:14:51Z
+++

Post-processing and screen-space techniques: bloom, depth of field, TAA, SSR, decals, transparency, render targets.

---

## Milestone M13: GPU-Driven

+++
status: open
created: 2026-11-23T02:11:50Z
+++

GPU-driven rendering: indirect draws, GPU culling and LOD, deferred, visibility-buffer and tiled shading, render graph.

---

## Milestone M14: Materials

+++
status: closed
created: 2026-11-23T02:11:50Z
updated: 2026-11-23T02:14:51Z
closed: 2026-11-23T02:14:51Z
+++

Material authoring: ShaderGraph DSL and node editor, MaterialX per-pixel nodes, cloth materials.

---

## Milestone M15: Demo

+++
status: open
created: 2026-11-23T02:11:50Z
updated: 2026-11-23T02:14:51Z
+++

Demo app, keynote and SceneView UI.

---

## Milestone M16: glTF-Extensions

+++
status: closed
created: 2026-11-23T02:11:50Z
updated: 2026-11-23T02:14:51Z
closed: 2026-11-23T02:14:51Z
+++

glTF extensions not yet supported: Draco, Gaussian splatting, IES lights.

---

## Milestone M17: Lighting-and-GI

+++
status: open
created: 2026-11-23T02:14:51Z
+++

Lighting and global illumination: area lights, cookies, probes, lightmaps and baking, screen-space GI, subsurface scattering.

---

## Milestone M18: Assets-and-Materials

+++
status: open
created: 2026-11-23T02:14:51Z
+++

Asset formats and material authoring: USD, glTF extensions, MaterialX, ShaderGraph, shader modifiers.

---
