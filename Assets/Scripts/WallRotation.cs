using UnityEngine;

public class WallMovement : MonoBehaviour
{
    [SerializeField] private float speed;

    // Update is called once per frame
    void FixedUpdate()
    {
        transform.Rotate(0, speed * Time.fixedDeltaTime, 0);
        Physics.SyncTransforms();
    }
}
