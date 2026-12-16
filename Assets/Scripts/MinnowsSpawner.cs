using UnityEngine;

public class MinnowsSpawner : MonoBehaviour
{
    [SerializeField] private BoxCollider spawnBounds;
    [SerializeField] private BoxCollider safeZone;
    [SerializeField] private GameObject preyPrefab;
    [SerializeField] public int preyCount = 5;
    [SerializeField] private LayerMask wallMask;
    [SerializeField] private LayerMask preyMask;
    [SerializeField] private float spawnRadius = 0.5f;
    [SerializeField] private GameObject hatPrefab;

    // Called once by RoundManager at game start
    public void SpawnInitialPrey()
    {
        for (int i = 0; i < preyCount; i++)
        {
            SpawnOnePrey();
        }
    }

    // Called by RoundManager for each surviving Prey at the start of a new round
    public void RespawnSurvivor(Prey prey)
    {
        prey.gameObject.SetActive(true);
        prey.ResetForNewRound();
        prey.Teleport(GetSafeSpawnPosition());
    }

    private void SpawnOnePrey()
    {
        Vector3 spawnPos = GetSafeSpawnPosition();
        GameObject minnow = Instantiate(preyPrefab, spawnPos, Quaternion.identity);
        Prey prey = minnow.GetComponent<Prey>();
        prey.SetSafeZone(safeZone);

        GameObject hat = Instantiate(hatPrefab, prey.transform);

        hat.transform.localPosition = new Vector3(0, .6f, 0); // .6f is the height of the hat above the minnow's head

        // Give hat a random color
        Renderer hatRenderer = hat.GetComponent<Renderer>();

        if (hatRenderer != null)
        {
            hatRenderer.material.color = Random.ColorHSV(
                0f, 1f,      // Hue
                0.7f, 1f,    // Saturation
                0.8f, 1f     // Brightness
            );
        }
    }

    Vector3 GetRandomPosition()
    {
        Vector3 center = spawnBounds.bounds.center;
        Vector3 extents = spawnBounds.bounds.extents;
        float x = Random.Range(center.x - extents.x, center.x + extents.x);
        float z = Random.Range(center.z - extents.z, center.z + extents.z);
        return new Vector3(x, 2f, z);
    }

    public Vector3 GetSafeSpawnPosition()
    {
        for (int i = 0; i < 20; i++) // retry limit
        {
            Vector3 pos = GetRandomPosition();
            if (!Physics.CheckSphere(pos, spawnRadius, wallMask) && !Physics.CheckSphere(pos, spawnRadius, preyMask))
            {
                return pos;
            }
        }
        return GetRandomPosition(); // fallback
    }
}