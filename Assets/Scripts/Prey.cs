
using Unity.VisualScripting;
using UnityEngine;
using Random = UnityEngine.Random;
public class Prey : Agent
{
    [Header("Vision Variables")]
    [SerializeField] private float viewRange = 10f;
    [SerializeField] private float viewCone = 270f;
    [SerializeField] private LayerMask predatorMask;

    [Header("speed random Variables")]
    [SerializeField] private float minSpeed = 15f;
    [SerializeField] private float maxSpeed = 30f;
    [SerializeField] private float minTurnSpeed = 2f;
    [SerializeField] private float maxTurnSpeed = 5f;
    [SerializeField] private float sprintSpeedMultiplierMin = 1.5f;
    [SerializeField] private float sprintSpeedMultiplierMax = 2.5f;

    [Header("Stamina Variables")]
    [SerializeField] private float minStamina = 1f;
    [SerializeField] private float maxStamina = 3f;
    [SerializeField] private float staminaDrain = 1f;
    [SerializeField] private float staminaRegen = 0.5f;
    [SerializeField] private float sprintRange = 10f;

    [Header("Prey Separation")]
    [SerializeField] private float separationRadius = 1f;
    [Tooltip("How strongly the prey will avoid other prey")]
    [SerializeField] private float separationStrength = 1f;
    [SerializeField] private LayerMask preyMask;

    [Header("Visual Feedback")]
    [SerializeField] private Color normalColor;
    [SerializeField] private Color sprintColor;
    [SerializeField] private float colorLerpSpeed = 5f;

    
    private float stamina;
    private bool isSprinting;
    private float baseSpeed;
    private float sprintSpeed;
    private bool hasSurvived;

    private BoxCollider safeZone;
    private Transform currentThreat;
    private Renderer rend;

    protected override void Start()
    {
        base.Start();

        baseSpeed = Random.Range(minSpeed, maxSpeed);
        turnSpeed = Random.Range(minTurnSpeed, maxTurnSpeed);
        stamina = Random.Range(minStamina, maxStamina);
        sprintSpeed = baseSpeed * Random.Range(sprintSpeedMultiplierMin, sprintSpeedMultiplierMax);
        SetSpeed(baseSpeed);
        rend = GetComponent<Renderer>();
    }
    protected override void Update()
    {
        base.Update();
        UpdateStamina();
        UpdateColor();

    }
    private Vector3 Flee()
    {
        // Flee in opposite direction of predator
        Vector3 dir = (transform.position - currentThreat.position).normalized;
        dir.y = 0; // Ignore vertical difference
        return dir;
    }
    protected override Vector3 ComputeBehavior()
    {
        currentThreat = DetectNearestTarget(viewRange, viewCone, predatorMask);

        Vector3 safeDirection = MoveTowardSafeZone();
        Vector3 separation = Separation(separationRadius, preyMask) * separationStrength;

        if (currentThreat != null)
        {
            Vector3 fleeDirection = Flee();

            bool wantsToSprint = Vector3.Distance(transform.position, currentThreat.position) < sprintRange
                                  && stamina > 1; // Only sprint if stamina is above 1 to avoid getting stuck with no stamina

            isSprinting = wantsToSprint;
            SetSpeed(isSprinting ? sprintSpeed : baseSpeed);

            return (safeDirection + fleeDirection + separation).normalized;
        }

        isSprinting = false;
        SetSpeed(baseSpeed);
        return (safeDirection + separation).normalized;
    }

    private void UpdateStamina()
    {
        if (isSprinting)
        {
            stamina -= staminaDrain * Time.deltaTime;

            if (stamina <= 0)
            {
                stamina = 0;
                isSprinting = false;
            }
        }
        else
        {
            stamina += staminaRegen * Time.deltaTime;
            stamina = Mathf.Min(stamina, maxStamina);
        }
    }

    private void UpdateColor()
    {
        if (rend == null) return;

        Color targetColor = isSprinting ? sprintColor : normalColor;
        rend.material.color = Color.Lerp(rend.material.color, targetColor, colorLerpSpeed * Time.deltaTime);
    }
    protected Vector3 MoveTowardSafeZone()
    {
        Vector3 direction = safeZone.ClosestPoint(transform.position) - transform.position;

        // We don't want the minnows trying to move vertically
        direction.y = 0;

        return direction.normalized;
    }

    public void SetSafeZone(BoxCollider zone)
    {
        safeZone = zone;
    }

    private void OnTriggerEnter(Collider other)
    {
        if (other.CompareTag("SafeZone") && !hasSurvived)
        {
            hasSurvived = true;
            RoundManager.Instance.ReportPreySurvived(this);
        }

        if (other.GetComponent<Predator>() != null)
        {
            RoundManager.Instance.ReportPreyEaten();
            Destroy(gameObject);
        }
    }

    public void ResetForNewRound()
    {
        hasSurvived = false;
    }

    // Shows vision cone and line to nearest predator 
    private void OnDrawGizmos()
    {
        Gizmos.color = Color.green;

        float halfAngle = viewCone * 0.5f;

        // Calculate left boundary of cone
        Vector3 leftDir = Quaternion.Euler(0, -halfAngle, 0) * transform.forward;

        // Calculate right boundary of cone
        Vector3 rightDir = Quaternion.Euler(0, halfAngle, 0) * transform.forward;

        // Draw the lines
        Gizmos.DrawLine(transform.position, transform.position + leftDir * viewRange);
        Gizmos.DrawLine(transform.position, transform.position + rightDir * viewRange);

        // Draw line towards nearest predator
        
        if (currentThreat != null)
        {
            Gizmos.color = Color.blue;
            Gizmos.DrawLine(transform.position, currentThreat.position);
        }

        // Draw arc for vision cone
        Gizmos.color = Color.green;
        int segments = 20;
        Vector3 prevPoint = transform.position + leftDir * viewRange;

        for (int i = 1; i <= segments; i++)
        {
            float angle = Mathf.Lerp(-halfAngle, halfAngle, i / (float)segments);
            Vector3 dir = Quaternion.Euler(0, angle, 0) * transform.forward;
            Vector3 nextPoint = transform.position + dir * viewRange;

            Gizmos.DrawLine(prevPoint, nextPoint);
            prevPoint = nextPoint;
        }
    }

}
