using System.Collections.Generic;
using UnityEngine;

public class SharkSpawner : MonoBehaviour
{
    [SerializeField] private BoxCollider spawnBounds;
    [SerializeField] private GameObject predatorPrefab;
    [SerializeField] public int sharkCount = 5;
    [SerializeField] private LayerMask wallMask;
    [SerializeField] private LayerMask predatorMask;
    [SerializeField] private float spawnRadius = 0.5f;

    private List<GameObject> activeSharks = new List<GameObject>();

    // Called once by RoundManager at game start
    public void SpawnInitialSharks()
    {
        SpawnSharks(sharkCount);
    }

    // Called by RoundManager at the start of each new round —
    // destroys last round's sharks and spawns the new (usually higher) count
    public void RespawnSharks(int count)
    {
        foreach (GameObject shark in activeSharks)
        {
            if (shark != null) Destroy(shark);
        }
        activeSharks.Clear();

        SpawnSharks(count);
    }

    private void SpawnSharks(int count)
    {
        for (int i = 0; i < count; i++)
        {
            Vector3 spawnPos = GetSafeSpawnPosition();
            GameObject shark = Instantiate(predatorPrefab, spawnPos, Quaternion.identity);
            activeSharks.Add(shark);
        }
    }

    Vector3 GetRandomPosition()
    {
        Bounds bounds = spawnBounds.bounds;
        float x = Random.Range(bounds.min.x, bounds.max.x);
        float z = Random.Range(bounds.min.z, bounds.max.z);
        return new Vector3(x, 2f, z);
    }

    Vector3 GetSafeSpawnPosition()
    {
        for (int i = 0; i < 20; i++)
        {
            Vector3 pos = GetRandomPosition();
            if (!Physics.CheckSphere(pos, spawnRadius, wallMask) && !Physics.CheckSphere(pos, spawnRadius, predatorMask))
            {
                return pos;
            }
        }
        return GetRandomPosition();
    }
}