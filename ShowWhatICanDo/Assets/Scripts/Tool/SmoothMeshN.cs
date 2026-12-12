using System.Collections;
using System.Collections.Generic;
using UnityEditor;
using UnityEngine;

public class SmoothMeshN : EditorWindow
{
    [MenuItem("Tools/SmoothMeshN")]
    public static void Open()
    {
        EditorWindow.GetWindow<SmoothMeshN>();
    }

    static private string TheFindObject;
    static private string TheNameOfObject;
    static private GameObject obj;
    public GUIContent gUI = new GUIContent();
    public GUIContent gUI1 = new GUIContent();

    #region 处理数据
    Vector3[] verts ;
    Vector3[] normals;
    int[] tris ;
    Color[] colors ;
    #endregion



    private void OnGUI()
    {
        gUI.text = EditorGUILayout.TextField("物体名称", gUI.text, GUILayout.MinWidth(100));
        gUI1.text = EditorGUILayout.TextField("检测到的物体", gUI1.text, GUILayout.MinWidth(100));
        TheNameOfObject = gUI.text;
        TheFindObject = gUI1.text;

        if(GUILayout.Button("获取物体测试"))
        {
            TheNameOfObject = gUI.text;
            if(string.IsNullOrEmpty(TheNameOfObject))
            {
                Debug.Log("SmoothMeshN: 没有输入物体名称");
                return;
            }    
            Test();
        }
        if(GUILayout.Button("测试获取Mesh"))
        {
            if(obj == null)
            {
                Debug.LogWarning("SmoothMeshN: 先获取物体再说");
                return;
            }
            MeshN();
        }
        if(GUILayout.Button("测试正方体"))
        {
            if(obj == null)
            {
                Debug.LogWarning("SmoothMeshN: 先获取物体再说");
                return;
            }
            SetCubeMesh();
        }
    }
    public void SetCubeMesh()
    {
        GameObject go = GameObject.Find(TheNameOfObject);
        if (go == null)
        {
            Debug.Log("SmoothMeshN: 没有找到对应物体");
            return;
        }
        else
        {
            MeshFilter mf = go.GetComponent<MeshFilter>();
            Mesh work = Object.Instantiate(mf.sharedMesh);
            mf.sharedMesh = work;
            Mesh temp = mf.sharedMesh;
            Color[] colors2 = temp.colors;
            if (colors2 == null || colors2.Length != temp.vertexCount)
            {
                colors2 = new Color[temp.vertexCount];
            }
            for (int i = 0; i < colors2.Length; i++)
            {
                colors2[i] = new Color(0.577f, 0.577f, 0.577f, 1f);
                Debug.Log($"进度{i}%");
            }
            temp.SetColors(colors2);
            mf.sharedMesh = temp;
            AssetDatabase.SaveAssets();
            Debug.Log("设置完成");

        }
    }
    public void Test()
    {
        obj = GameObject.Find(TheNameOfObject);
        if (obj == null)
        {
            Debug.Log("SmoothMeshN: 没有找到对应物体");
            return;
        }
        else Debug.Log("SmoothMeshN: 找到了对应物体");
        string path = obj.name;
        Transform temp = obj.transform;
        while(temp.transform.parent != null)
        {
            temp = temp.parent;
            path = temp.name + "/" + path;
        }
        Debug.Log(path);
        gUI1.text = path;

    }
    public void MeshN()
    {

        Mesh mesh;
        MeshFilter mf = obj.GetComponent<MeshFilter>();
        if (mf == null)
        {
            Debug.LogWarning("对应物体没有MeshFilter组件");
            return;
        }
        mesh = mf.sharedMesh;
        Mesh work = Object.Instantiate(mesh);
        verts = work.vertices;
        normals = work.normals;
        tris = work.triangles;
        colors = new Color[verts.Length];
        colors = work.colors;
        Debug.Log("获取成功");
        AssetDatabase.CreateAsset(work,"Assets/Art/3D/SmoothNormal/"+
                                        mesh.name +
                                        "_SN.asset");
        Work(work, mf);
    }
    public void Work(Mesh work, MeshFilter mf)
    {
        int i0,i1,i2;
        Vector3 a, b, c,faceN,n;
        Dictionary<(int,int,int), Vector3> accum = new Dictionary<(int,int,int), Vector3>();
        for (int i = 0;i<tris.Length;i++)
        {
            i0 = tris[i];
            i1 = tris[++i];
            i2 = tris[++i];
            a = verts[i0];
            b = verts[i1];
            c = verts[i2];
            faceN = Vector3.Cross(b - a,c - a);
            addAccum(getKey(a), faceN, accum);
            addAccum(getKey(b), faceN, accum);
            addAccum(getKey(c), faceN, accum);
            
        }
        for (int i = 0; i < verts.Length; i++)
        {
            n = accum[getKey(verts[i])].normalized;
            n = n * 0.5f + new Vector3(0.5f,0.5f,0.5f);
            colors[i] = new Vector4( n.x ,n.y,n.z, 1);
        }
        work.SetColors(colors);
        mf.sharedMesh = work;
        AssetDatabase.SaveAssets();
    }
    public void addAccum((int, int, int) k,Vector3 faceN, Dictionary<(int, int, int), Vector3> accum)
    {
        if (accum.ContainsKey(k)) accum[k] += faceN;
        else accum[k] = faceN;
    }
    public (int, int, int) getKey(Vector3 p) => (   Mathf.RoundToInt(p.x * 10000f), 
                                                    Mathf.RoundToInt(p.y * 10000f), 
                                                    Mathf.RoundToInt(p.z * 10000f));

}
