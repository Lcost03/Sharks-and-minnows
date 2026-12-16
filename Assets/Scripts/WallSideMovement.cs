using UnityEngine;

public class WallSideMovement : MonoBehaviour
{
    [SerializeField] private float speed;
    [SerializeField] private float distance;
    private Vector3 startPos;
    private Vector3 endPos;
    // Start is called once before the first execution of Update after the MonoBehaviour is created
    void Start()
    {
        startPos = transform.position;
        endPos = startPos + new Vector3(distance, 0, 0);
    }

    // Update is called once per frame
    void Update()
    {
        float time = Mathf.PingPong(Time.time * speed, 1);
        transform.position = Vector3.Lerp(startPos, endPos, time);
    }
}
