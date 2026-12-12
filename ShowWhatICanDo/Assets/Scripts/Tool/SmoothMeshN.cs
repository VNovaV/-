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

    private void OnGUI()
    {
        gUI.text = EditorGUILayout.TextField("物体名称", gUI.text, GUILayout.MinWidth(100));
        gUI1.text = EditorGUILayout.TextField("检测到的物体", gUI1.text, GUILayout.MinWidth(100));
        TheNameOfObject = gUI.text;
        TheFindObject = gUI1.text;

        if(GUILayout.Button("获取物体测试"))
        {
            TheNameOfObject = gUI.text;
            if(TheNameOfObject == null)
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
            temp = obj.transform.parent;
            path = temp.name + "/" + path;
        }
        Debug.Log(path);
        gUI1.text = path;

    }
    public void MeshN()
    {
        List<Vector3> PointNormal = new List<Vector3> ();
        Mesh mesh;
        MeshFilter mf = obj.GetComponent<MeshFilter>();
        if (mf == null)
        {
            Debug.LogWarning("对应物体没有MeshFilter组件");
            return;
        }
        mesh = mf.mesh;
        mesh.GetNormals(PointNormal);
        Debug.Log("获取成功");
    }
}
