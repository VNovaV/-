using System.Collections;
using System.Collections.Generic;
using UnityEditor;
using Unity.VisualScripting;
using UnityEngine;

public class CubeMesh : EditorWindow
{
    [MenuItem("Tools/Test")]
    public static void open()
    {

        EditorWindow.GetWindow<CubeMesh>();
    }
  

}
