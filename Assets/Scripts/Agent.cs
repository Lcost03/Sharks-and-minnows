using UnityEngine;

public abstract class Agent : MonoBehaviour
{
    private Vector3 position;
    private Vector3 wanderDir;
    private float radius;
    private SphereCollider sphere;

    protected float speed;
    protected float turnSpeed;
    private float groundHeight;

    [Header("Wall Avoidance")]
    [SerializeField] private float lookAheadDistance;
    [SerializeField] private LayerMask wallMask;


    protected virtual void Start()
    {
        sphere = GetComponent<SphereCollider>();
        radius = sphere.radius * transform.localScale.x; // scale radius by object scale
        position = transform.position;
        groundHeight = transform.position.y;
    }

    protected virtual void Update()
    {
        // Push out if a wall has rotated into agent this frame
        Collider[] overlaps = Physics.OverlapSphere(position, radius, wallMask);
        foreach (Collider col in overlaps)
        {
            Vector3 pushDir;
            float pushDist;
            if (Physics.ComputePenetration(GetComponent<Collider>(), position, transform.rotation, col, col.transform.position, col.transform.rotation,
                out pushDir, out pushDist))
            {
                position += pushDir * pushDist;
            }
        }

        // Vector determined by behavior (e.g. fleeing, chasing)
        Vector3 behaviorVector = ComputeBehavior();

        // Possible directions to try, in order of preference
        Vector3[] candidateVectors = {
        behaviorVector,
        transform.forward,
        Quaternion.Euler(0,  30f, 0) * transform.forward,
        Quaternion.Euler(0, -30f, 0) * transform.forward,
        Quaternion.Euler(0,  60f, 0) * transform.forward,
        Quaternion.Euler(0, -60f, 0) * transform.forward,
        Quaternion.Euler(0,  90f, 0) * transform.forward,
        Quaternion.Euler(0, -90f, 0) * transform.forward,
        -transform.forward,
        };

        // Default if no suitable direction is found (turn around)
        Vector3 chosen = -transform.forward;
        foreach (var dir in candidateVectors)
        {
            if (!Physics.SphereCast(position, radius, dir.normalized, out _, lookAheadDistance, wallMask))
            {
                chosen = dir.normalized;
                break;
            }
        }

        // Smoothly rotate towards chosen direction 
        transform.forward = Vector3.Slerp(transform.forward, chosen, turnSpeed * Time.deltaTime);

        // Calculate next position based on final direction and speed
        Vector3 nextPos = position + transform.forward * speed * Time.deltaTime;
        // Keep agent grounded
        nextPos.y = groundHeight;

        position = nextPos;
        transform.position = position;
    }

    protected Transform DetectNearestTarget(float range, float coneAngle, LayerMask mask)
    {
        // Get all colliders in range on target layer
        Collider[] hits = Physics.OverlapSphere(position, range, mask);

        Transform closest = null;
        float closestDist = Mathf.Infinity;

        foreach (Collider c in hits)
        {
            // Check if within vision cone
            Vector3 toTarget = c.transform.position - position;
            float distance = toTarget.magnitude;
            Vector3 dirToTarget = toTarget.normalized;
            float angle = Vector3.Angle(transform.forward, dirToTarget);

            // Check if target is within vision cone angle
            if (angle < coneAngle * 0.5f)
            {
                RaycastHit hit;
                // Check if target is obscured by wall
                if (Physics.Raycast(position, dirToTarget, out hit, distance, wallMask))
                {
                    continue;
                }


                if (distance < closestDist)
                {
                    closestDist = distance;
                    closest = c.transform;
                }
            }
        }

        return closest;
    }

    protected Vector3 Wander()
    {
        // Slowly change wander direction over time
        wanderDir += new Vector3(Random.Range(-1f, 1f), 0, Random.Range(-1f, 1f)) * 0.2f;

        wanderDir = wanderDir.normalized;

        return wanderDir;
    }

    // Boid behavior so agents dont overlap each other
    protected Vector3 Separation(float separationRadius, LayerMask agentMask)
    {
        Collider[] nearbyAgents = Physics.OverlapSphere(
            transform.position,
            separationRadius,
            agentMask
        );

        Vector3 separationVector = Vector3.zero;

        foreach (Collider other in nearbyAgents)
        {
            if (other.gameObject == gameObject)
                continue;

            Vector3 awayVector = transform.position - other.transform.position;

            // Ignore vertical difference
            awayVector.y = 0f;

            float distance = awayVector.magnitude;

            if (distance > 0f)
            {
                separationVector += awayVector.normalized / distance;
            }
        }

        return separationVector;
    }

    public void Teleport(Vector3 newPosition)
    {
        position = newPosition;
        transform.position = newPosition;
        groundHeight = newPosition.y; // keep grounding consistent with the new spot too
    }
    protected void SetSpeed(float newSpeed)
    {
        speed = newSpeed;
    }

    protected void SetTurnSpeed(float newTurnSpeed)
    {
        turnSpeed = newTurnSpeed;
    }


    protected abstract Vector3 ComputeBehavior();
}