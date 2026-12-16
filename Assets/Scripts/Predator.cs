using System;
using UnityEngine;
using static UnityEngine.GraphicsBuffer;

public class Predator : Agent
{
    [Header("Vision Variables")]
    [SerializeField] private float viewRange = 10f;
    [SerializeField] private float viewCone = 90f;
    [SerializeField] private LayerMask preyMask;

    [Header("Movement Variables")]
    [SerializeField] private int searchSpeed;
    [SerializeField] private int chaseSpeed;
    [SerializeField] private int predTurnSpeed;

    private Transform currentTarget;

    [Header("Dash Variables")]
    [SerializeField] private float dashSpeed = 10f;
    [SerializeField] private float dashDuration = 0.3f;
    [SerializeField] private float dashCooldown = 2f;
    [SerializeField] private float dashRange = 5f;

    [Header("Predator Separation")]
    [SerializeField] private float separationRadius = 1.5f;
    [SerializeField] private float separationStrength = 2f;
    [SerializeField] private LayerMask predatorMask;

    [Header("Visual Feedback")]
    [SerializeField] private Color idleColor;
    [SerializeField] private Color alertColor;
    [SerializeField] private float colorLerpSpeed = 5f;

    [SerializeField] private ParticleSystem dashEffect;
    private bool isDashing;
    private float dashDurationTimer;
    private float dashCooldownTimer;
    private Renderer rend;

    protected override void Start()
    {
        base.Start();

        SetSpeed(searchSpeed);
        SetTurnSpeed(predTurnSpeed);
        rend = GetComponent<Renderer>();

    }
    protected override void Update()
    {
        base.Update();
        UpdateDash();
        UpdateColor();
    }

    private void UpdateDash()
    {
        if (dashCooldownTimer > 0)
        {
            dashCooldownTimer -= Time.deltaTime;
        }

        if (isDashing)
        {
            dashDurationTimer -= Time.deltaTime;

            if (dashDurationTimer <= 0)
            {
                isDashing = false;
                dashCooldownTimer = dashCooldown;
            }
        }
    }
    private void UpdateColor()
    {
        if (rend == null) return;

        Color targetColor = currentTarget != null ? alertColor : idleColor;
        rend.material.color = Color.Lerp(rend.material.color, targetColor, colorLerpSpeed * Time.deltaTime);
    }

    private Vector3 ChasePrey()
    {
        Vector3 toTarget = currentTarget.position - transform.position;
        float distance = toTarget.magnitude;

        if (isDashing)
        {
            // Already mid-dash — just keep moving, don't restart the timer
            SetSpeed(dashSpeed);
        }
        else if (distance < dashRange && dashCooldownTimer <= 0)
        {
            StartDash();
        }
        else
        {
            SetSpeed(chaseSpeed);
        }

        return toTarget.normalized;
    }

    protected override Vector3 ComputeBehavior()
    {
        // Check for nearby prey and chase if one is detected, otherwise wander
        currentTarget = DetectNearestTarget(viewRange, viewCone, preyMask);

        Vector3 separation = Separation(separationRadius, predatorMask) * separationStrength;

        if (currentTarget != null)
        {
            SetSpeed(chaseSpeed);
            Vector3 chase = ChasePrey();
            return(chase + separation).normalized;
        }
        SetSpeed(searchSpeed);
        return (Wander() + separation).normalized;
    }

    private void StartDash()
    {
        isDashing = true;
        dashDurationTimer = dashDuration;

        SetSpeed(dashSpeed);

        dashEffect.Play();
    }

    


    // Shows vision cone and line to nearest prey 
    private void OnDrawGizmos()
    {
        Gizmos.color = Color.yellow;

        float halfAngle = viewCone * 0.5f;

        // Calculate left boundary of cone
        Vector3 leftDir = Quaternion.Euler(0, -halfAngle, 0) * transform.forward;

        // Calculate right boundary of cone
        Vector3 rightDir = Quaternion.Euler(0, halfAngle, 0) * transform.forward;

        // Draw the lines
        Gizmos.DrawLine(transform.position, transform.position + leftDir * viewRange);
        Gizmos.DrawLine(transform.position, transform.position + rightDir * viewRange);

        // Draw line to nearest prey
        if (currentTarget != null)
        {
            Gizmos.color = Color.red;
            Gizmos.DrawLine(transform.position, currentTarget.position);
        }

        // Draw arc for vision cone
        Gizmos.color = Color.yellow;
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
