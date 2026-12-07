# 展示我能做到的事情

## 渲染篇章

## NPR Character Shader (Unity URP 14)

二次元角色卡通渲染实现：描边、Ramp 明暗、卡通高光、边缘光、SDF 面部阴影。

- 技术栈：Unity 2022.3 / URP 14 / HLSL
- 核心文件：Assets/Shader/thebase.shader（身体）、faceTest.shader（面部）

##  *LSF*

~~~
# 3D / 模型
git lfs track "*.fbx"
git lfs track "*.FBX"
git lfs track "*.blend"
git lfs track "*.obj"

# 图片（Unity 项目里 png/jpg 通常很大）
git lfs track "*.png"
git lfs track "*.jpg"
git lfs track "*.jpeg"
git lfs track "*.tga"
git lfs track "*.psd"

# 音视频
git lfs track "*.wav"
git lfs track "*.mp3"
git lfs track "*.ogg"
git lfs track "*.mp4"
git lfs track "*.mov"

# 二进制依赖 / 打包产物
git lfs track "*.dll"
git lfs track "*.so"
git lfs track "*.a"
git lfs track "*.ttf"
git lfs track "*.otf"
git lfs track "*.unitypackage"
~~~

